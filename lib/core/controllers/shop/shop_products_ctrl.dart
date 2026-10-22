import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/shop/product_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lambda/modules/network_util.dart';

/// Дэлгүүрийн барааны жагсаалт (backend: /api/shop/products, /api/shop/product/*).
class ShopProductsController extends GetxController {
  final NetworkUtil _http = Get.find();

  static const maxPhotos = 5;

  var products = <Product>[];
  bool loading = true;
  bool failed = false;

  final name = TextEditingController();
  final car = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();

  /// Нэмэх гэж буй барааны зургууд (local зам).
  final photos = <String>[];

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final list = Product.listFrom(
      await ApiCache.get(_http, '/api/shop/products'),
    );
    failed = list == null;
    if (list != null) products = list;
    loading = false;
    update();
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (f == null) return;
      photos.add(f.path);
      update();
    } catch (_) {
      Get.snackbar('Зураг', 'Зураг сонгож чадсангүй');
    }
  }

  void removePhoto(int i) {
    photos.removeAt(i);
    update();
  }

  /// Sheet нээхийн өмнө талбаруудыг цэвэрлэнэ.
  void resetForm() {
    for (final c in [name, car, price, stock]) {
      c.clear();
    }
    photos.clear();
  }

  bool _saving = false;

  Future<void> add() async {
    if (_saving) return;
    final n = name.text.trim();
    final p = parseMoney(price.text);
    if (n.isEmpty || p <= 0) {
      Get.snackbar('Бараа нэмэх', 'Нэр болон үнээ оруулна уу');
      return;
    }
    _saving = true;
    showLoading();
    final urls = <String>[];
    for (final path in photos) {
      final url = await uploadImage(path);
      if (url == null) return _fail('Зураг байршуулж чадсангүй');
      urls.add(url);
    }
    final res = await _http.postNotShowError('/api/shop/product/save', {
      'name': n,
      'car_label': car.text.trim(),
      'price': p,
      'stock': parseMoney(stock.text),
      'images': urls,
    });
    final list = Product.listFrom(res);
    if (list == null) {
      return _fail(res is Map ? '${res['msg'] ?? ''}' : null);
    }
    products = list;
    resetForm();
    hideLoading();
    _saving = false;
    update();
    Get.back(); // sheet-ийг хаана
  }

  Future<void> _fail(String? message) async {
    _saving = false;
    hideLoading();
    await showResultDialog(
      success: false,
      title: 'Алдаа гарлаа',
      message: (message ?? '').isEmpty ? null : message,
    );
  }

  Future<void> remove(Product p) async {
    final sure = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: C.card,
        title: const Text('Бараа устгах уу?'),
        content: Text(p.name, style: const TextStyle(color: C.muted)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Болих', style: TextStyle(color: C.muted)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Устгах',
              style: TextStyle(color: Color(0xFFFF5C5C)),
            ),
          ),
        ],
      ),
    );
    if (sure != true) return;
    showLoading();
    final list = Product.listFrom(
      await _http.postNotShowError('/api/shop/product/delete', {'id': p.id}),
    );
    hideLoading();
    if (list == null) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    products = list;
    update();
  }

  @override
  void onClose() {
    for (final c in [name, car, price, stock]) {
      c.dispose();
    }
    super.onClose();
  }
}
