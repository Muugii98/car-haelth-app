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

  /// Самбарын табууд: 0 = шинэ хүсэлт, 1 = илгээсэн санал, 2 = захиалга.
  static const ordersTab = 2;

  final NetworkUtil _http = Get.find();

  int navIndex = homeIndex;
  int tab = 0;
  int period = 1; // тайлан: 0 = өнөөдөр, 1 = 7 хоног, 2 = сар
  var list = <ShopRequest>[];
  var sent = <SentOffer>[];
  var orders = <ShopOrder>[];

  /// Уншаагүй мэдэгдлийн тоо (нүүр дээрх хонхны тоо).
  int unread = 0;

  /// Идэвхтэй (дуусаагүй) захиалгын тоо.
  int get activeOrders => orders.where((o) => !o.isDone).length;

  /// Төлбөрийг шалгаж, "Хүлээн авлаа" дарах шаардлагатай захиалгын тоо.
  int get needsCheck => orders.where((o) => o.canConfirmPaid).length;

  /// Идэвхтэй захиалгын нийт дүн.
  int get activeAmount =>
      orders.where((o) => !o.isDone).fold(0, (sum, o) => sum + o.amount);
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
    loadUnread();
  }

  /// "Дахин оролдох": skeleton харуулж байгаад дахин татна.
  Future<void> retry() {
    loading = true;
    update();
    return load();
  }

  Future<void> load() async {
    final List<dynamic> results;
    try {
      // Сүлжээ удаан/гацсан үед Dio-ийн timeout (15–30 сек) хүртэл skeleton дээр
      // үлдэхгүй: 15 сек-ээс удвал алдаа гэж үзээд "Дахин оролдох" харуулна.
      results = await Future.wait([
        ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'new'}),
        ApiCache.get(_http, '/api/shop/requests', params: {'tab': 'sent'}),
        ApiCache.get(_http, '/api/shop/orders'),
      ]).timeout(const Duration(seconds: 15));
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
    // Мэдэгдлийн тоог тусад нь шинэчилнэ (алдаа гарсан ч самбар ажиллана).
    unawaited(loadUnread(force: true));
  }

  /// Уншаагүй мэдэгдлийн тоог backend-ээс авна.
  Future<void> loadUnread({bool force = false}) async {
    try {
      final res = await ApiCache.get(
        _http,
        '/api/notification/list',
        force: force,
      );
      if (res is Map && res['status'] == true) {
        unread = jsonList(
          res['data'],
          (n) => toBool(n['read']),
        ).where((read) => !read).length;
        update();
      }
    } catch (e) {
      debugPrint('shop unread алдаа: $e');
    }
  }

  /// Мэдэгдлийн хуудас нээж, буцаж ирэхэд тоог шинэчилнэ.
  Future<void> openNotifications() async {
    await Get.toNamed('/notifications');
    await loadUnread(force: true);
  }

  void setNav(int i) {
    navIndex = i;
    update();
    // Нүүр таб руу буцах бүрт хонхны тоог шинэчилнэ.
    if (i == homeIndex) unawaited(loadUnread(force: true));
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
    final label = o.nextLabel;
    if (next == null || label == null) return;
    final ok = await confirmDialog(
      title: 'Захиалгын төлөв солих уу?',
      message:
          '${o.no} · ${o.title}\n'
          'Шинэ төлөв: «$label». Буцаах боломжгүй.',
      confirmLabel: label,
    );
    if (!ok) return;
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

  /// Банкны данс оруулаагүй бол санал бичихээс өмнө мэдээлэл рүү шилжүүлэх эсэхийг асууна.
  /// Үргэлжлүүлж болох бол true. (Эцсийн шалгалтыг backend `bank_required`-аар хийнэ.)
  Future<bool> ensureBank() async {
    if (appController.shopHasBank) return true;
    await _askBank();
    return false;
  }

  Future<void> _askBank() async {
    final go = await confirmDialog(
      title: 'Данс бүртгэгдээгүй байна',
      message:
          'Хэрэглэгч төлбөрөө таны данс руу шууд шилжүүлнэ. '
          'Санал илгээхийн өмнө ${appController.businessOf} мэдээлэл хэсгээс '
          'данс бүртгүүлэх хүсэлт илгээнэ үү. Админ баталсны дараа идэвхжинэ.',
      confirmLabel: 'Хүсэлт илгээх',
    );
    if (go) unawaited(Get.toNamed('/shop-info'));
  }

  /// paid_by_user | disputed → confirmed_paid: дансандаа мөнгө орсныг шалгаад баталгаажуулна.
  Future<void> confirmPaid(ShopOrder o) async {
    if (!o.canConfirmPaid) return;
    final ok = await confirmDialog(
      title: 'Төлбөр орсон уу?',
      message:
          'Дансандаа ${money(o.amount)} орсныг шалгана уу'
          '${o.referenceCode.isEmpty ? '' : ' (гүйлгээний утга: ${o.referenceCode})'}. '
          'Баталгаажуулсны дараа хэрэглэгчид мэдэгдэл очно.',
      confirmLabel: 'Хүлээн авлаа',
    );
    if (!ok) return;
    final res = await runWithLoading(
      () =>
          _http.postNotShowError('/api/shop/order/confirm-paid', {'id': o.id}),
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
    await showResultDialog(
      success: true,
      title: '${(res as Map)['msg'] ?? 'Төлбөр баталгаажлаа'}',
    );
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
    if (res is Map && res['code'] == 'bank_required') {
      // Sheet-ийг хаагаад дансны мэдээлэл рүү чиглүүлнэ.
      popRoute();
      await _askBank();
      return;
    }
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
    popRoute('${res['msg'] ?? 'Санал амжилттай илгээгдлээ'}');
    unawaited(load());
  }

  @override
  void onClose() {
    price.dispose();
    super.onClose();
  }
}
