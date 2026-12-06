import 'dart:async';

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/models/request/sent_offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/core/models/request/shop_report_model.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:car_health/core/utils/network_util.dart';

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
    priceError = null;
  }

  /// Үнийн талбарын доор харагдах алдаа (snackbar биш).
  String? priceError;

  void onPriceChanged(String _) {
    if (priceError == null) return;
    priceError = null;
    update();
  }

  Future<void> pickOfferPhoto(ImageSource source) async {
    final path = await pickImagePath(source);
    if (path == null) return;
    offerPhotos.add(path);
    update();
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
    final ok = res is Map && res['status'] == true;
    if (ok) _reports[p] = ShopReport.fromJson(jsonMap(res['data']));
    // Хүлээх хооронд өөр үе сонгосон бол тухайн үеийн loading/алдааг
    // хуучин хариугаар өөрчлөхгүй (кэшид хадгалсан нь хангалттай).
    if (p != period) return;
    reportFailed = !ok && !_reports.containsKey(p);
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
    final List<dynamic> results;
    try {
      results = await Future.wait([
        ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'new'}),
        ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'sent'}),
        ApiCache.get(_http, '/api/shop/orders'),
      ]);
    } catch (e) {
      debugPrint('shop dashboard load алдаа: $e');
      failed = true;
      loading = false;
      update();
      return;
    }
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

  Future<void> logout() => appController.confirmLogout();

  /// Хүсэлтийг энэ төхөөрөмж дээр жагсаалтаас нууна (серверт хадгалахгүй).
  /// Доор "Буцаах" товчтой мессеж гарч, буруу дарсан бол сэргээнэ.
  void skip(ShopRequest r) {
    final at = list.indexOf(r);
    _skipped.add(r.id);
    list.remove(r);
    update();
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'Алгаслаа',
      r.title,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
      mainButton: TextButton(
        onPressed: () {
          Get.closeCurrentSnackbar();
          _undoSkip(r, at);
        },
        child: const Text('Буцаах', style: TextStyle(color: C.orange)),
      ),
    );
  }

  void _undoSkip(ShopRequest r, int at) {
    if (!_skipped.remove(r.id) || list.contains(r)) return;
    list.insert(at.clamp(0, list.length), r);
    update();
  }

  /// Захиалгын төлөвийг дараагийн шатанд шилжүүлнэ (paid → shipped → delivered).
  Future<void> advanceOrder(ShopOrder o) async {
    final next = o.nextStatus;
    if (next == null) return;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/shop/order/status', {
        'id': o.id,
        'status': next,
      }),
    );
    final list = ShopOrder.listFrom(res);
    if (list == null) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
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
      priceError = 'Үнээ оруулна уу';
      update();
      return;
    }
    _sending = true;
    showLoading();
    final urls = await uploadAll(offerPhotos);
    if (urls == null) {
      hideLoading();
      _sending = false;
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: 'Зураг байршуулж чадсангүй',
      );
      return;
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
        message: apiMsg(res),
      );
      return;
    }
    resetOffer();
    list.remove(r);
    update();
    // Sheet-ийг амжилтын мессежтэй хаана; амжилтын dialog-ийг дуудагч тал
    // (хуудсаа хаасны дараа) харуулна — эс бөгөөс дараах Get.back() dialog-ийг хаана.
    Get.back(result: '${res['msg'] ?? 'Санал амжилттай илгээгдлээ'}');
    unawaited(load());
  }

  @override
  void onClose() {
    price.dispose();
    super.onClose();
  }
}
