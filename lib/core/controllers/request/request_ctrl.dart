import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/ui/views/component/car_picker_sheet.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lambda/modules/network_util.dart';

class RequestController extends GetxController {
  final NetworkUtil _http = Get.find();

  var cars = <Car>[];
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
    loadCars();
  }

  Future<void> loadCars() async {
    final list = Car.listFrom(await ApiCache.get(_http, '/api/car/list'));
    if (list != null) cars = list;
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

  void pickCar() => showCarPickerSheet(
    cars: cars,
    selectedId: car.id,
    onPick: (c) {
      _carId = c.id;
      update();
    },
  );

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
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (f == null) return;
      photos.add(f.path);
      update();
    } catch (_) {
      Get.snackbar('Зураг', 'Зураг сонгож чадсангүй');
    }
  }

  void removePhoto(int i) {
    photos.removeAt(i);
    update();
  }

  bool _submitting = false;

  Future<void> submit() async {
    if (_submitting) return;
    final isRepair = tab == 1;
    final repairName = isOtherRepair
        ? customRepair.text.trim()
        : repairTypes[repairType];
    final title = isRepair ? 'Засвар: $repairName' : name.text.trim();
    if (isRepair ? repairName.isEmpty : title.isEmpty) {
      Get.snackbar(
        'Хүсэлт',
        isRepair ? 'Засварын төрлөө бичнэ үү' : 'Сэлбэгийн нэрээ оруулна уу',
      );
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

    _submitting = true;
    showLoading();
    final urls = <String>[];
    for (final path in photos) {
      final url = await uploadImage(path);
      if (url == null) return _fail();
      urls.add(url);
    }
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
    _submitting = false;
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
    _submitting = false;
    hideLoading();
    await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  @override
  void onClose() {
    name.dispose();
    note.dispose();
    repairNote.dispose();
    customRepair.dispose();
    super.onClose();
  }
}
