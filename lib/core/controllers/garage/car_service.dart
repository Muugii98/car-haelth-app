import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Хэрэглэгчийн машинуудын нэг эх сурвалж (/api/car/list). Нүүр, ангилал,
/// хүсэлт, гараж бүгд эндээс уншина; гаражид өөрчлөлт орвол бүгд шинэчлэгдэнэ
/// (`GetBuilder<CarService>` эсвэл [addListener]).
class CarService extends GetxController {
  static CarService get to => Get.find();

  final NetworkUtil _http = Get.find();

  var cars = <Car>[];

  /// Анхны ачаалал дууссан эсэх.
  bool loaded = false;

  /// Сүүлийн ачаалал амжилтгүй болсон эсэх (машингүй гэдгээс ялгана).
  bool failed = false;

  bool get hasCar => cars.isNotEmpty;

  /// [reset] бүрд нэмэгдэнэ. Logout-оос өмнө эхэлсэн хүсэлтийн хариу дараагийн
  /// хэрэглэгчийн жагсаалтыг дарж бичихгүйн тулд хүсэлтийн өмнө авч, [apply]-д өгнө.
  int get epoch => _epoch;
  int _epoch = 0;

  /// Гаражийн идэвхтэй (default) машин, байхгүй бол эхнийх.
  Car get activeCar => cars.isEmpty
      ? Car.none
      : cars.firstWhere((c) => c.isDefault, orElse: () => cars.first);

  /// Серверээс татна. Амжилттай бол true.
  Future<bool> load({bool force = false}) async {
    final e = _epoch;
    final res = await ApiCache.get(_http, '/api/car/list', force: force);
    if (e != _epoch) return false; // энэ хооронд гарсан
    final ok = apply(res, epoch: e);
    failed = !ok;
    update();
    return ok;
  }

  /// `{status, data:[...]}` хариуг (list/default/delete) хэрэгжүүлнэ.
  /// [epoch] нь хүсэлтийн өмнөх [CarService.epoch]; өөрчлөгдсөн бол үл тооно.
  bool apply(dynamic res, {required int epoch}) {
    if (epoch != _epoch) return false;
    final list = Car.listFrom(res);
    loaded = true;
    if (list == null) {
      update();
      return false;
    }
    cars = list;
    update();
    return true;
  }

  /// Шинэ машин хадгалаад жагсаалтыг шинэчилнэ. Амжилттай бол зөвхөн машин
  /// нэмэх хуудсуудыг хааж, дуудсан газар руу (гараж, хүсэлт, ангилал) буцна:
  /// хүсэлтийн бичсэн текст, зураг алга болохгүй. Үгүй бол алдааны dialog.
  Future<void> saveAndReturn(Car c) async {
    final e = _epoch;
    showLoading();
    final res = await _http.postNotShowError('/api/car/save', c.toJson());
    final ok = e == _epoch && res is Map && res['status'] == true;
    if (ok) await load(force: true);
    hideLoading();
    if (!ok) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return;
    }
    Get.until((r) => r.isFirst || !_addCarRoutes.contains(r.settings.name));
  }

  static const _addCarRoutes = {'/add-car', '/add-car-custom'};

  /// Гарах үед цэвэрлэнэ.
  void reset() {
    _epoch++;
    cars = [];
    loaded = false;
    failed = false;
    update();
  }
}
