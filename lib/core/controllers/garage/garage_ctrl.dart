import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Гаражийн хуудас: машинуудыг backend-ээс (/api/car/*) авч, идэвхтэй машиныг сонгоно.
class GarageController extends GetxController {
  final NetworkUtil _http = Get.find();

  List<Car> get cars => CarService.to.cars;

  /// Идэвхтэй (default) машины индекс; [cars]-аас үргэлж шинээр тооцно.
  int get active {
    final i = cars.indexWhere((c) => c.isDefault);
    return i < 0 ? 0 : i;
  }

  bool loading = true;

  @override
  void onInit() {
    super.onInit();
    // Машины жагсаалт хаанаас ч өөрчлөгдсөн (машин нэмэх, logout) гараж шинэчлэгдэнэ.
    CarService.to.addListener(update);
    load();
  }

  @override
  void onClose() {
    CarService.to.removeListener(update);
    super.onClose();
  }

  /// Ачаалал амжилтгүй болсон (сүлжээгүй г.м.): хоосон гараж гэж харуулахгүй.
  bool get failed => CarService.to.failed;

  Future<void> load({bool force = false}) async {
    await CarService.to.load(force: force);
    loading = false;
    update();
  }

  Future<void> retry() async {
    loading = true;
    update();
    await load(force: true);
  }

  /// Хариуг [CarService]-д хэрэгжүүлнэ: нүүр, ангилал, хүсэлт бүгд шинэчлэгдэнэ.
  bool _apply(dynamic res, int epoch) {
    if (!CarService.to.apply(res, epoch: epoch)) return false;
    update();
    return true;
  }

  void openAddCar() => Get.toNamed('/add-car');

  Future<void> select(int i) async {
    if (i == active) return;
    final car = cars[i];
    final epoch = CarService.to.epoch;
    final ok = await runWithLoading(
      () async => _apply(
        await _http.postNotShowError('/api/car/default', {'id': car.id}),
        epoch,
      ),
    );
    if (!ok) await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  Future<void> remove(int i) async {
    // Dialog нээлттэй байх хооронд жагсаалт шинэчлэгдэж болох тул машиныг
    // индексээр биш, өмнө нь авсан объектоор устгана.
    final car = cars[i];
    final epoch = CarService.to.epoch;
    final sure = await confirmDialog(
      title: 'Машин устгах уу?',
      message: car.name,
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    final ok = await runWithLoading(
      () async => _apply(
        await _http.postNotShowError('/api/car/delete', {'id': car.id}),
        epoch,
      ),
    );
    if (!ok) await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }
}
