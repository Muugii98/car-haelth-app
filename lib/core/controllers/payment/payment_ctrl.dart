import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

class PaymentController extends GetxController {
  /// (тэмдэг, нэр, тайлбар, logo asset).
  /// ТОДОРХОЙЛОЛТ: төлбөрийн систем (QPay, StorePay, Pocket) холбогдтол "Төлөх" дарахад
  /// захиалга шууд төлөгдсөн төлөвтэй үүснэ (`/api/order/create`).
  static const methods = <(String, String, String, String?)>[
    ('₮', 'Данснаас төлөх', 'Апп доторх данснаас', null),
    ('SP', 'StorePay', 'Хуваан төлөх', 'assets/images/storepay.svg'),
    ('P', 'Pocket', 'Хуваан төлөх', 'assets/images/pocket_icon.png'),
  ];

  final NetworkUtil _http = Get.find();

  final Offer offer = Get.arguments as Offer;
  bool pickup = true;
  int method = 0;
  bool _paying = false;

  String get methodName => methods[method].$2;

  String subtitle(int i) => methods[i].$3;

  void setPickup(bool v) {
    pickup = v;
    update();
  }

  void setMethod(int i) {
    method = i;
    update();
  }

  Future<void> pay() async {
    if (_paying) return;
    _paying = true;
    showLoading();
    final res = await _http.postNotShowError('/api/order/create', {
      'offer_id': offer.id,
      'delivery': pickup ? 0 : 1,
      'method': methodName,
    });
    hideLoading();
    if (res is! Map || res['status'] != true) {
      _paying = false;
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: res is Map && '${res['msg'] ?? ''}'.isNotEmpty
            ? '${res['msg']}'
            : null,
      );
      return;
    }
    final no = (res['data'] as Map?)?['no'];
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Төлбөр амжилттай төлөгдлөө'}',
      message: no != null ? 'Захиалгын дугаар $no' : null,
      buttonLabel: 'Захиалга харах',
      onClose: _openOrders,
    );
    _paying = false;
  }

  /// Нүүр хуудсыг (хүсэлтийн жагсаалт) шинэчлээд "Миний захиалга" руу шилжинэ.
  void _openOrders() {
    Get.until((r) => r.isFirst);
    if (Get.isRegistered<HomeController>()) Get.find<HomeController>().load();
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().updateTabSelection(MainController.homeIndex);
    }
    Get.toNamed('/orders');
  }
}
