import 'dart:async';

import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Сонгосон саналаар захиалга баталгаажуулах.
/// Төлбөр систем дамжихгүй: "Баталгаажуулах" дарахад захиалга `pending` төлөвтэй,
/// гүйлгээний утгатай үүсэж (`/api/order/create`), дэлгүүрийн данс харагдах
/// шилжүүлгийн дэлгэц (`/order-transfer`) нээгдэнэ.
class PaymentController extends GetxController {
  /// (тэмдэг, нэр, тайлбар, logo asset, түлхүүр). Профайлын "Төлбөрийн хэлбэр" хуудсанд харагдана.
  /// Захиалгын төлбөр одоогоор зөвхөн дэлгүүрийн данс руу шууд шилжүүлгээр явна.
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
  bool _busy = false;

  /// Хүргэлтээр авах үед сонгосон хаяг. Сонгоогүй бол үндсэн хаяг,
  /// байхгүй бол эхний хаягийг ашиглана.
  var addresses = <Address>[];
  int? _addressId;
  Future<void>? _addressReady;

  Address? get deliveryAddress {
    if (addresses.isEmpty) return null;
    for (final a in addresses) {
      if (a.id == _addressId) return a;
    }
    return addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
  }

  @override
  void onInit() {
    super.onInit();
    _addressReady = _loadAddress();
  }

  Future<void> _loadAddress({bool force = false}) async {
    final res = await ApiCache.get(_http, '/api/address/list', force: force);
    if (res is! Map || res['status'] != true) return;
    addresses = jsonList(res['data'], Address.fromJson);
    if (!addresses.any((a) => a.id == _addressId)) _addressId = null;
    update();
  }

  /// Checkout дээрх хаягийг сонгоно (глобал "үндсэн хаяг"-ыг өөрчлөхгүй).
  void selectAddress(Address a) {
    _addressId = a.id;
    update();
  }

  /// Хаяг нэмэх/удирдах. Буцаж ирэхэд шинээр нэмсэн хаягийг автоматаар сонгоно.
  Future<void> manageAddress() async {
    final before = {for (final a in addresses) a.id};
    final oldDefault = addresses.where((a) => a.isDefault);
    final oldDefaultId = oldDefault.isEmpty ? null : oldDefault.first.id;
    await Get.toNamed('/addresses');
    await _loadAddress(force: true);
    final added = addresses.where((a) => !before.contains(a.id)).toList();
    if (added.isNotEmpty) {
      _addressId = added.last.id;
    } else {
      final defaults = addresses.where((a) => a.isDefault);
      // Зөвхөн үндсэн хаяг өөрчлөгдсөн үед сонголтыг шинэчилнэ.
      if (defaults.isNotEmpty && defaults.first.id != oldDefaultId) {
        _addressId = defaults.first.id;
      }
    }
    update();
  }

  /// Хүсэлтийн нэр: саналын жагсаалтаас ирсэн бол түүний гарчиг, эс бөгөөс
  /// энэ сешнд үүсгэсэн хүсэлтийн нэр.
  String get title {
    if (Get.isRegistered<OffersController>()) {
      final t = Get.find<OffersController>().title;
      if (t.isNotEmpty) return t;
    }
    return Get.find<AppController>().requestTitle;
  }

  void setPickup(bool v) {
    pickup = v;
    update();
  }

  Future<void> confirm() async {
    if (_busy) return;
    _busy = true;
    if (!pickup) await _addressReady;
    if (!pickup && deliveryAddress == null) {
      final go = await confirmDialog(
        title: 'Хүргэлтийн хаяг байхгүй',
        message: 'Хүргэлтээр авахын тулд эхлээд хүргэлтийн хаягаа бүртгэнэ үү.',
        confirmLabel: 'Хаяг нэмэх',
      );
      _busy = false;
      if (go) await manageAddress();
      return;
    }
    final ok = await confirmDialog(
      title: 'Захиалга баталгаажуулах уу?',
      message:
          '${title.isEmpty ? 'Сонгосон санал' : '«$title»'} · '
          '${pickup ? 'Өөрөө очиж авах' : 'Хүргэлт'}\n'
          '${pickup ? '' : 'Хаяг: ${deliveryAddress!.title} · ${deliveryAddress!.detail}\n'}'
          'Дүн: ${money(offer.price)}\n\n'
          'Баталгаажуулсны дараа дэлгүүрийн данс руу шилжүүлнэ.',
      confirmLabel: 'Баталгаажуулах',
    );
    if (!ok) {
      _busy = false;
      return;
    }
    showLoading();
    final res = await _http.postNotShowError('/api/order/create', {
      'offer_id': offer.id,
      'delivery': pickup ? 0 : 1,
      if (!pickup) 'address_id': deliveryAddress!.id,
    });
    hideLoading();
    _busy = false;
    final order = OrderDetail.from(res);
    if (order == null) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return;
    }
    // Санал сонгогдсон тул хүсэлтийн жагсаалт, саналын жагсаалтыг шинэчилнэ.
    if (Get.isRegistered<HomeController>()) {
      unawaited(Get.find<HomeController>().load());
    }
    if (Get.isRegistered<OffersController>()) {
      unawaited(Get.find<OffersController>().load());
    }
    unawaited(Get.offNamed('/order-transfer', arguments: order));
  }
}
