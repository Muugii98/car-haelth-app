import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Захиалгад үнэлгээ, сэтгэгдэл илгээнэ (/api/order/review). Амжилттай бол
/// шинэчлэгдсэн захиалга, үгүй бол алдааны dialog харуулаад null.
Future<OrderDetail?> submitOrderReview(
  NetworkUtil http, {
  required int orderId,
  required int rating,
  String comment = '',
}) async {
  final res = await runWithLoading(
    () => http.postNotShowError('/api/order/review', {
      'id': orderId,
      'rating': rating,
      'comment': comment.trim(),
    }),
  );
  final o = OrderDetail.from(res);
  if (o == null) {
    await showResultDialog(
      success: false,
      title: 'Үнэлгээ илгээгдсэнгүй',
      message: apiMsg(res),
    );
  }
  return o;
}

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

  /// Жагсаалтаас үнэлгээ өгнө. Амжилттай бол жагсаалтыг шинэчилнэ.
  Future<bool> review(int orderId, int rating, String comment) async {
    final o = await submitOrderReview(
      _http,
      orderId: orderId,
      rating: rating,
      comment: comment,
    );
    if (o == null) return false;
    await load();
    return true;
  }

  void setDone(bool v) {
    done = v;
    update();
  }
}
