import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/models/request/sent_offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/core/models/request/shop_report_model.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lambda/modules/network_util.dart';

/// Дэлгүүрийн самбар: ирсэн хүсэлтүүд ба илгээсэн саналууд (backend: /api/shop/*).
class ShopDashboardController extends GetxController {
  static const homeIndex = 0;
  static const reportIndex = 1;
  static const profileIndex = 2;

  final NetworkUtil _http = Get.find();

  int navIndex = homeIndex;
  int tab = 0;
  int period = 1; // тайлан: 0 = өнөөдөр, 1 = 7 хоног, 2 = сар
  var list = <ShopRequest>[];
  var sent = <SentOffer>[];
  var orders = <ShopOrder>[];

  /// Идэвхтэй (дуусаагүй) захиалгын тоо.
  int get activeOrders => orders.where((o) => !o.isDone).length;
  final _skipped = <int>{};
  final price = TextEditingController();
  bool loading = true;
  bool failed = false;
  bool _sending = false;

  // ---- Саналд хавсаргах барааны зураг ----
  static const maxOfferPhotos = 5;
  final offerPhotos = <String>[];

  /// Санал илгээх sheet нээхийн өмнө үнэ, зургийг цэвэрлэнэ.
  void resetOffer() {
    price.clear();
    offerPhotos.clear();
  }

  Future<void> pickOfferPhoto(ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (f == null) return;
      offerPhotos.add(f.path);
      update();
    } catch (_) {
      Get.snackbar('Зураг', 'Зураг сонгож чадсангүй');
    }
  }

  void removeOfferPhoto(int i) {
    offerPhotos.removeAt(i);
    update();
  }

  // ---- Тайлан (/api/shop/report) ----
  static const _periodKeys = ['today', 'week', 'month'];
  final _reports = <int, ShopReport>{};
  bool reportLoading = true;
  bool reportFailed = false;

  ShopReport get report => _reports[period] ?? const ShopReport();

  Future<void> loadReport() async {
    final p = period;
    final res = await ApiCache.get(
      _http,
      '/api/shop/report',
      params: {'period': _periodKeys[p]},
    );
    if (res is Map && res['status'] == true) {
      _reports[p] = ShopReport.fromJson(res['data'] as Map);
      reportFailed = false;
    } else {
      reportFailed = !_reports.containsKey(p);
    }
    reportLoading = false;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    load();
    loadReport();
  }

  Future<void> load() async {
    final results = await Future.wait([
      ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'new'}),
      ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'sent'}),
      ApiCache.get(_http, '/api/shop/orders'),
    ]);
    final fresh = ShopRequest.listFrom(results[0]);
    final sentList = ShopRequest.listFrom(results[1]);
    final orderList = ShopOrder.listFrom(results[2]);
    if (orderList != null) orders = orderList;
    failed = fresh == null || sentList == null || orderList == null;
    if (fresh != null) {
      list = fresh.where((r) => !_skipped.contains(r.id)).toList();
    }
    if (sentList != null) sent = sentList.map(SentOffer.from).toList();
    loading = false;
    update();
  }

  void setNav(int i) {
    navIndex = i;
    update();
  }

  void setPeriod(int i) {
    period = i;
    reportLoading = !_reports.containsKey(i);
    update();
    loadReport();
  }

  void setTab(int i) {
    tab = i;
    update();
  }

  void logout() {
    appController.logout();
    Get.offAllNamed('/login');
  }

  /// Хүсэлтийг энэ төхөөрөмж дээр жагсаалтаас нууна (серверт хадгалахгүй).
  void skip(ShopRequest r) {
    _skipped.add(r.id);
    list.remove(r);
    update();
  }

  /// Захиалгын төлөвийг дараагийн шатанд шилжүүлнэ (paid → shipped → delivered).
  Future<void> advanceOrder(ShopOrder o) async {
    final next = o.nextStatus;
    if (next == null) return;
    showLoading();
    final res = await _http.postNotShowError('/api/shop/order/status', {
      'id': o.id,
      'status': next,
    });
    hideLoading();
    final list = ShopOrder.listFrom(res);
    if (list == null) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: res is Map && '${res['msg'] ?? ''}'.isNotEmpty
            ? '${res['msg']}'
            : null,
      );
      return;
    }
    orders = list;
    update();
  }

  Future<void> sendOffer(ShopRequest r) async {
    if (_sending) return;
    final v = parseMoney(price.text);
    if (v <= 0) {
      Get.snackbar('Санал илгээх', 'Үнээ оруулна уу');
      return;
    }
    _sending = true;
    showLoading();
    final urls = <String>[];
    for (final path in offerPhotos) {
      final url = await uploadImage(path);
      if (url == null) {
        hideLoading();
        _sending = false;
        await showResultDialog(
          success: false,
          title: 'Алдаа гарлаа',
          message: 'Зураг байршуулж чадсангүй',
        );
        return;
      }
      urls.add(url);
    }
    final res = await _http.postNotShowError('/api/shop/offer', {
      'request_id': r.id,
      'price': v,
      'images': urls,
    });
    hideLoading();
    _sending = false;
    if (res is! Map || res['status'] != true) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: res is Map && '${res['msg'] ?? ''}'.isNotEmpty
            ? '${res['msg']}'
            : null,
      );
      return;
    }
    resetOffer();
    list.remove(r); // дэлгэрэнгүй хуудас үүнээр хаагдах эсэхийг мэднэ
    update();
    Get.back(); // санал илгээх sheet-ийг хаана
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Санал амжилттай илгээгдлээ'}',
    );
    load();
  }

  @override
  void onClose() {
    price.dispose();
    super.onClose();
  }
}
