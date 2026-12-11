import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:car_health/core/utils/network_util.dart';

class RequestController extends GetxController {
  final NetworkUtil _http = Get.find();

  List<Car> get cars => CarService.to.cars;
  bool carsLoading = true;
  final name = TextEditingController(
    text: Get.arguments is String ? Get.arguments as String : '',
  );
  final note = TextEditingController();
  static const repairTypes = [
    'Хөдөлгүүр',
    'Тоормос',
    'Түдгэлзүүр',
    'Цахилгаан',
    'Оношилгоо',
    'Тос солих',
    'Бусад',
  ];

  /// "Бусад" сонгосон үед засварын төрлийг гараар бичнэ.
  static const otherIndex = 6;
  final customRepair = TextEditingController();
  bool get isOtherRepair => repairType == otherIndex;

  final repairNote = TextEditingController();
  int tab = 0; // 0 = сэлбэг хайх, 1 = авто засвар
  int repairType = 0;
  int cond = 2;
  static const maxPhotos = 5;
  final photos = <String>[];

  @override
  void onInit() {
    super.onInit();
    // Хүсэлт бичих явцад машин нэмбэл картанд шууд харагдана.
    CarService.to.addListener(update);
    loadCars();
    // Бичиж эхлэхэд алдааны мессежийг арилгана.
    name.addListener(_clearErrors);
    customRepair.addListener(_clearErrors);
  }

  /// Талбар дээр харуулах алдаа (snackbar-ын оронд).
  String? nameError, repairError;

  void _clearErrors() {
    if (nameError == null && repairError == null) return;
    nameError = repairError = null;
    update();
  }

  Future<void> loadCars() async {
    await CarService.to.load();
    carsLoading = false;
    update();
  }

  /// Хүсэлтэд сонгосон машин (анхдагч нь гаражийн идэвхтэй машин).
  int? _carId;

  Car get car {
    if (cars.isEmpty) return Car.none;
    return cars.firstWhere(
      (c) => c.id == _carId,
      orElse: () =>
          cars.firstWhere((c) => c.isDefault, orElse: () => cars.first),
    );
  }

  /// Машин сонгох sheet-ээс сонгосон машин.
  void selectCar(Car c) {
    _carId = c.id;
    update();
  }

  void setTab(int i) {
    tab = i;
    update();
  }

  void setRepairType(int i) {
    repairType = i;
    update();
  }

  void setCond(int i) {
    cond = i;
    update();
  }

  Future<void> pickPhoto(ImageSource source) async {
    final path = await pickImagePath(source);
    if (path == null) return;
    photos.add(path);
    update();
  }

  void removePhoto(int i) {
    photos.removeAt(i);
    update();
  }

  bool _submitting = false;
  bool get submitting => _submitting;

  void _setSubmitting(bool v) {
    _submitting = v;
    update();
  }

  Future<void> submit() async {
    if (_submitting) return;
    final isRepair = tab == 1;
    final repairName = isOtherRepair
        ? customRepair.text.trim()
        : repairTypes[repairType];
    final title = isRepair ? 'Засвар: $repairName' : name.text.trim();
    if (isRepair ? repairName.isEmpty : title.isEmpty) {
      if (isRepair) {
        repairError = 'Засварын төрлөө бичнэ үү';
      } else {
        nameError = 'Сэлбэгийн нэрээ оруулна уу';
      }
      update();
      return;
    }
    if (cars.isEmpty) {
      await showResultDialog(
        success: false,
        title: 'Машин бүртгээгүй байна',
        message: 'Хүсэлт илгээхийн тулд эхлээд гаражид машинаа нэмнэ үү.',
      );
      return;
    }

    _setSubmitting(true);
    showLoading();
    final urls = await uploadAll(photos);
    if (urls == null) return _fail();
    final res = await _http.postNotShowError('/api/request/create', {
      'title': title,
      'car_id': car.id,
      'condition': isRepair ? 'any' : const ['new', 'used', 'any'][cond],
      'note': (isRepair ? repairNote : note).text.trim(),
      'photos': urls,
    });
    final ok = res is Map && res['status'] == true;
    if (!ok) return _fail();
    Get.find<AppController>().requestTitle = title;
    hideLoading();
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Хүсэлт амжилттай илгээгдлээ'}',
      onClose: _goHome,
    );
    _setSubmitting(false);
  }

  /// Нүүр хуудас руу буцаж, шинэ хүсэлтийг жагсаалтад харуулахаар шинэчилнэ.
  void _goHome() {
    Get.until((r) => r.isFirst);
    final main = Get.find<MainController>();
    final alreadyHome = main.selectedIndex == MainController.homeIndex;
    main.updateTabSelection(MainController.homeIndex);
    // Өөр таб дээр байсан бол updateTabSelection өөрөө шинэчилнэ.
    if (alreadyHome) Get.find<HomeController>().load();
  }

  Future<void> _fail() async {
    _setSubmitting(false);
    hideLoading();
    await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  @override
  void onClose() {
    CarService.to.removeListener(update);
    name.removeListener(_clearErrors);
    customRepair.removeListener(_clearErrors);
    name.dispose();
    note.dispose();
    repairNote.dispose();
    customRepair.dispose();
    super.onClose();
  }
}
