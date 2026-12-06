import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Миний захиалга: backend-ээс (/api/order/list) авна.
class OrdersController extends GetxController {
  final NetworkUtil _http = Get.find();

  var orders = <Order>[];
  bool done = false;
  bool loading = true;
  bool failed = false;

  /// Сонгосон табын захиалгууд.
  List<Order> get items => orders.where((o) => o.isDone == done).toList();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final list = Order.listFrom(await ApiCache.get(_http, '/api/order/list'));
    failed = list == null;
    if (list != null) orders = list;
    loading = false;
    update();
  }

  void setDone(bool v) {
    done = v;
    update();
  }
}
