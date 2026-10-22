import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:car_health/core/models/request/my_request_model.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// Нүүр хуудас: идэвхтэй машин, түгээмэл сэлбэг, миний хүсэлтүүдийг backend-ээс авна.
class HomeController extends GetxController {
  final MainController _main = Get.find();
  final NetworkUtil _http = Get.find();

  final RefreshController refreshController = RefreshController(
    initialRefresh: false,
  );

  Car car = Car.none;

  /// Уншаагүй мэдэгдлийн тоо (хонхны цэгт).
  int unread = 0;

  /// Анхны ачаалал дуустал skeleton харуулна (доош татаж шинэчлэхэд харуулахгүй).
  bool loading = true;
  var popularParts = <Part>[];
  var requests = <MyRequest>[];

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
    load();
  }

  Future<void> load({bool force = false}) async {
    await Future.wait([
      _loadCar(),
      _loadPopular(force),
      _loadRequests(),
      _loadUnread(),
    ]);
    loading = false;
    update();
  }

  /// Доош татаж шинэчлэх (SmartRefresher).
  Future<void> onRefresh() async {
    await load(force: true);
    refreshController.refreshCompleted();
  }

  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }

  Future<void> _loadCar() async {
    final cars = Car.listFrom(await ApiCache.get(_http, '/api/car/list'));
    if (cars == null) return;
    car = cars.isEmpty
        ? Car.none
        : cars.firstWhere((c) => c.isDefault, orElse: () => cars.first);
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
      unread = (res['data'] as List)
          .where((n) => (n as Map)['read'] != true)
          .length;
    }
  }

  /// Мэдэгдлийн хуудас нээнэ; буцаж ирэхэд уншаагүй тоог шинэчилнэ.
  Future<void> openNotifications() async {
    await Get.toNamed('/notifications');
    await _loadUnread();
    update();
  }

  Future<void> _loadRequests() async {
    final list = MyRequest.listFrom(
      await ApiCache.get(_http, '/api/request/list'),
    );
    if (list != null) requests = list;
  }

  void openGarage() => _main.updateTabSelection(MainController.garageIndex);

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
