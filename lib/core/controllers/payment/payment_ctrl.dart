import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

class PaymentController extends GetxController {
  /// (тэмдэг, нэр, тайлбар, logo asset).
  /// ТОДОРХОЙЛОЛТ: төлбөрийн систем (QPay, StorePay, Pocket) холбогдтол "Төлөх" дарахад
  /// захиалга шууд төлөгдсөн төлөвтэй үүснэ (`/api/order/create`).
  /// 5 дахь утга нь backend руу илгээх тогтвортой түлхүүр (`method`).
  static const methods = <(String, String, String, String?, String)>[
    // TODO(top-up): Данснаас төлөх түр хаагдсан — серверт үлдэгдэл/шалгалт
    // хэрэгжтэл идэвхжүүлэхгүй.
    // ('₮', 'Данснаас төлөх', 'Апп доторх данснаас', null, 'wallet'),
    (
      'SP',
      'StorePay',
      'Хуваан төлөх',
      'assets/images/storepay.svg',
      'storepay',
    ),
    ('P', 'Pocket', 'Хуваан төлөх', 'assets/images/pocket_icon.png', 'pocket'),
  ];

  final NetworkUtil _http = Get.find();

  final Offer offer = Get.arguments as Offer;
  bool pickup = true;
  int method = 0;
  bool _paying = false;

  String get methodName => methods[method].$2;

  /// Backend руу илгээх түлхүүр (label биш).
  String get methodKey => methods[method].$5;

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
      'method': methodKey,
    });
    hideLoading();
    if (res is! Map || res['status'] != true) {
      _paying = false;
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return;
    }
    final no = jsonMap(res['data'])['no'];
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
