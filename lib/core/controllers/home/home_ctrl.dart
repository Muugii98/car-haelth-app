import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:car_health/core/models/request/my_request_model.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// Нүүр хуудас: идэвхтэй машин, түгээмэл сэлбэг, миний хүсэлтүүдийг backend-ээс авна.
class HomeController extends GetxController {
  final MainController _main = Get.find();
  final NetworkUtil _http = Get.find();

  final RefreshController refreshController = RefreshController(
    initialRefresh: false,
  );

  /// Гаражийн идэвхтэй машин ([CarService]-ээс).
  Car get car => CarService.to.activeCar;

  /// Уншаагүй мэдэгдлийн тоо (хонхны цэгт).
  int unread = 0;

  /// Анхны ачаалал дуустал skeleton харуулна (доош татаж шинэчлэхэд харуулахгүй).
  bool loading = true;
  var popularParts = <Part>[];

  /// Нүүрэнд харуулах түгээмэл сэлбэгийн тоо; бусдыг "Бүгдийг харах"-аар
  /// Ангилал табаас үзнэ.
  static const partsPreview = 3;

  List<Part> get shownParts => popularParts.take(partsPreview).toList();

  var requests = <MyRequest>[];

  /// Хүсэлтийн жагсаалт ачаалж чадаагүй (хоосон гэдгээс ялгана).
  bool requestsFailed = false;

  bool get hasCar => CarService.to.hasCar;

  /// "Prius 20-д түгээмэл" гарчгийн машины нэр (үйлдвэрлэгчгүй). Машингүй бол null.
  String? get carShortName {
    if (!hasCar) return null;
    final words = car.name.split(' · ').first.split(' ');
    return words.length > 1 ? words.skip(1).join(' ') : words.first;
  }

  /// Машины чипний текст: "Toyota Prius 20 · 2009" (он байхгүй бол зөвхөн нэр).
  String get carLabel => !hasCar
      ? 'Машин нэмэх'
      : car.year.isEmpty
      ? car.name
      : '${car.name} · ${car.year}';

  // ---- Хүсэлтийн таб (төлвөөр) ----
  static const requestTabs = ['Идэвхтэй', 'Захиалсан', 'Хаагдсан'];
  int requestTab = 0;

  /// Хүсэлт аль табд хамаарах: 0 = нээлттэй, 1 = захиалга өгсөн (төлсөн), 2 = хаагдсан.
  int tabOf(MyRequest r) => switch (r.status) {
    'accepted' => 1,
    'closed' || 'cancelled' => 2,
    _ => 0,
  };

  List<MyRequest> get shownRequests =>
      requests.where((r) => tabOf(r) == requestTab).toList();

  int tabCount(int tab) => requests.where((r) => tabOf(r) == tab).length;

  void setRequestTab(int i) {
    requestTab = i;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    // Гаражид машин солигдвол энэ хуудсыг шинэчилнэ.
    CarService.to.addListener(update);
    load();
  }

  Future<void> load({bool force = false}) async {
    try {
      await Future.wait([
        _loadCar(),
        _loadPopular(force),
        _loadRequests(force),
        _loadUnread(),
      ]);
    } catch (e) {
      debugPrint('home load алдаа: $e');
    } finally {
      // Алдаа гарсан ч skeleton мөнхөд эргэлдэхгүй.
      loading = false;
      update();
    }
  }

  /// Доош татаж шинэчлэх (SmartRefresher).
  Future<void> onRefresh() async {
    try {
      await load(force: true);
    } finally {
      refreshController.refreshCompleted();
    }
  }

  @override
  void onClose() {
    CarService.to.removeListener(update);
    refreshController.dispose();
    super.onClose();
  }

  Future<void> _loadCar() async {
    await CarService.to.load();
  }

  Future<void> _loadPopular(bool force) async {
    final list = Category.listFrom(
      await ApiCache.get(
        _http,
        '/api/category/list',
        ttl: const Duration(minutes: 5),
        force: force,
      ),
    );
    if (list == null) return;
    popularParts = [for (final c in list) ...c.parts.where((p) => p.isPopular)];
  }

  Future<void> _loadUnread() async {
    final res = await ApiCache.get(_http, '/api/notification/list');
    if (res is Map && res['status'] == true) {
      unread = jsonList(
        res['data'],
        (n) => toBool(n['read']),
      ).where((read) => !read).length;
    }
  }

  /// Мэдэгдлийн хуудас нээнэ; буцаж ирэхэд уншаагүй тоог шинэчилнэ.
  Future<void> openNotifications() async {
    await Get.toNamed('/notifications');
    await _loadUnread();
    update();
  }

  Future<void> _loadRequests(bool force) async {
    final list = MyRequest.listFrom(
      await ApiCache.get(_http, '/api/request/list', force: force),
    );
    requestsFailed = list == null;
    if (list != null) requests = list;
  }

  Future<void> retry() async {
    loading = true;
    update();
    await load(force: true);
  }

  void openGarage() => _main.updateTabSelection(MainController.garageIndex);

  /// Бүх сэлбэгийг Ангилал табаас үзнэ.
  void openCategories() =>
      _main.updateTabSelection(MainController.categoryIndex);

  /// Хүсэлтэд ирсэн саналууд. [r] өгөөгүй бол хамгийн сүүлийн хүсэлт.
  void openOffers([MyRequest? r]) {
    final req = r ?? (requests.isEmpty ? null : requests.first);
    if (req == null) {
      Get.snackbar('Санал', 'Та хараахан хүсэлт илгээгээгүй байна');
      return;
    }
    Get.toNamed(
      '/offers',
      arguments: {'id': req.id, 'title': req.title, 'car': req.car},
    );
  }

  void openRequest() => Get.toNamed('/request');

  /// Түгээмэл сэлбэг дээр дарвал нэр нь бөглөгдсөн хүсэлтийн дэлгэц нээгдэнэ.
  void pickPart(String name) => Get.toNamed('/request', arguments: name);
}
