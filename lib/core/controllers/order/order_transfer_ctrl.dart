import 'dart:async';

import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/order/orders_ctrl.dart';
import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Захиалгын төлбөрийг дэлгүүрийн данс руу шууд шилжүүлэх дэлгэц.
/// Arguments: [OrderDetail] (баталгаажуулсны дараа шууд) эсвэл захиалгын id (int).
class OrderTransferController extends GetxController {
  final NetworkUtil _http = Get.find();

  late final int orderId;
  OrderDetail? order;
  bool loading = true;
  bool failed = false;

  /// "Төлбөр хийлээ" дарахад хавсаргах гүйлгээний зураг (local зам).
  /// Backend зураггүй "Төлбөр хийлээ"-г хүлээж авдаггүй тул заавал.
  String? receiptPath;
  bool _busy = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is OrderDetail) {
      orderId = args.id;
      order = args;
      loading = false;
    } else {
      orderId = toInt(args);
      load();
    }
  }

  Future<void> load() async {
    // Алдаа гарсан ч skeleton дээр гацахгүй байхаар loading-ийг заавал унтраана.
    OrderDetail? o;
    try {
      final res = await ApiCache.get(
        _http,
        '/api/order/detail',
        params: {'id': orderId},
      );
      o = OrderDetail.from(res);
    } catch (_) {
      o = null;
    } finally {
      if (o != null) order = o;
      failed = o == null && order == null;
      loading = false;
      update();
    }
  }

  /// Дансны дугаар, гүйлгээний утга зэргийг хуулна.
  Future<void> copy(String text, String label) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(label, '$text хуулагдлаа');
  }

  Future<void> pickReceipt(ImageSource source) async {
    final path = await pickImagePath(source, errorTitle: 'Гүйлгээний зураг');
    if (path == null) return;
    receiptPath = path;
    update();
  }

  void removeReceipt() {
    receiptPath = null;
    update();
  }

  /// Төлбөр хийсний дараа (paid_by_user/disputed) гүйлгээний зургийг нэн даруй
  /// сольж хадгална. `pending` үед зураг `markPaid`-тай хамт явна.
  Future<void> replaceReceipt(ImageSource source) async {
    final current = order;
    if (_busy ||
        current == null ||
        !current.canUpdateReceipt ||
        current.canMarkPaid) {
      return;
    }
    final path = await pickImagePath(source, errorTitle: 'Гүйлгээний зураг');
    if (path == null) return;
    _busy = true;
    showLoading();
    final url = await uploadImage(path);
    if (url == null) {
      hideLoading();
      _busy = false;
      await showResultDialog(
        success: false,
        title: 'Зураг байршуулж чадсангүй',
        message: 'Дахин оролдоно уу',
      );
      return;
    }
    final res = await _http.postNotShowError('/api/order/receipt', {
      'id': orderId,
      'receipt': url,
    });
    hideLoading();
    _busy = false;
    if (!_apply(res)) return;
    update();
    await showResultDialog(
      success: true,
      title: 'Зураг хадгалагдлаа',
      message: 'Дэлгүүр шинэ гүйлгээний зургийг харна.',
    );
  }

  /// pending → paid_by_user. Зургийг эхлээд байршуулна (заавал).
  Future<void> markPaid() async {
    if (_busy || order?.canMarkPaid != true) return;
    if (receiptPath == null) {
      Get.snackbar(
        'Гүйлгээний зураг',
        'Гүйлгээний зургаа хавсаргана уу',
      );
      return;
    }
    final o = order!;
    _busy = true;
    final ok = await confirmDialog(
      title: 'Төлбөр шилжүүлсэн үү?',
      message:
          '${money(o.amount)}-г дэлгүүрийн данс руу шилжүүлсэн эсэхээ '
          'шалгана уу.'
          '${o.referenceCode.isEmpty ? '' : ' Гүйлгээний утга: ${o.referenceCode}.'} '
          'Дэлгүүр дансаа шалгаж баталгаажуулна.',
      confirmLabel: 'Тийм, шилжүүлсэн',
    );
    if (!ok) {
      _busy = false;
      return;
    }
    showLoading();
    final receipt = await uploadImage(receiptPath!);
    if (receipt == null) {
      hideLoading();
      _busy = false;
      await showResultDialog(
        success: false,
        title: 'Зураг байршуулж чадсангүй',
        message: 'Интернэтээ шалгаад дахин оролдоно уу',
      );
      return;
    }
    final res = await _http.postNotShowError('/api/order/paid', {
      'id': orderId,
      'receipt': receipt,
    });
    hideLoading();
    _busy = false;
    if (!_apply(res)) return;
    receiptPath = null;
    update();
    await showResultDialog(
      success: true,
      title: 'Дэлгүүрт мэдэгдлээ',
      message: 'Дэлгүүр төлбөрөө шалгаад баталгаажуулна.',
    );
  }

  /// confirmed_paid → completed. Амжилттай бол true (хуудас үнэлгээний sheet нээнэ).
  Future<bool> complete() async {
    if (_busy || order?.canComplete != true) return false;
    final ok = await confirmDialog(
      title: 'Бараагаа хүлээн авсан уу?',
      message: 'Баталгаажуулсны дараа захиалга дуусна.',
      confirmLabel: 'Тийм, авсан',
    );
    if (!ok) return false;
    _busy = true;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/order/complete', {'id': orderId}),
    );
    _busy = false;
    if (!_apply(res)) return false;
    update();
    await showResultDialog(success: true, title: 'Захиалга дууслаа');
    return true;
  }

  /// Үнэлгээ, сэтгэгдэл илгээнэ. Амжилттай бол true.
  Future<bool> review(int rating, String comment) async {
    if (order?.canReview != true) return false;
    final o = await submitOrderReview(
      _http,
      orderId: orderId,
      rating: rating,
      comment: comment,
    );
    if (o == null) return false;
    order = o;
    _refreshLists();
    update();
    return true;
  }

  /// Амжилттай хариуг захиалгад оноож, бусад жагсаалтыг шинэчилнэ. Алдаа бол dialog.
  bool _apply(dynamic res) {
    final o = OrderDetail.from(res);
    if (o == null) {
      showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return false;
    }
    order = o;
    _refreshLists();
    return true;
  }

  /// Захиалгын жагсаалт болон нүүр хуудсыг шинэчилнэ.
  void _refreshLists() {
    if (Get.isRegistered<OrdersController>()) {
      unawaited(Get.find<OrdersController>().load());
    }
    if (Get.isRegistered<HomeController>()) {
      unawaited(Get.find<HomeController>().load());
    }
  }
}
