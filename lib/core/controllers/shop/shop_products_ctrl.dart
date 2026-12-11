import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/shop/product_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:car_health/core/utils/network_util.dart';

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
    final path = await pickImagePath(source);
    if (path == null) return;
    photos.add(path);
    update();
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
    nameError = priceError = null;
  }

  bool _saving = false;

  /// Талбаруудын доор харагдах алдаа (snackbar биш).
  String? nameError;
  String? priceError;

  /// Талбарт бичихэд тухайн алдааг арилгана.
  void clearError() {
    if (nameError == null && priceError == null) return;
    nameError = priceError = null;
    update();
  }

  Future<void> add() async {
    if (_saving) return;
    final n = name.text.trim();
    final p = parseMoney(price.text);
    nameError = n.isEmpty ? 'Нэрээ оруулна уу' : null;
    priceError = p <= 0 ? 'Үнээ оруулна уу' : null;
    if (nameError != null || priceError != null) {
      update();
      return;
    }
    _saving = true;
    showLoading();
    final urls = await uploadAll(photos);
    if (urls == null) return _fail('Зураг байршуулж чадсангүй');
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
    popRoute(); // sheet-ийг хаана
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
    final sure = await confirmDialog(
      title: 'Бараа устгах уу?',
      message: p.name,
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    final list = await runWithLoading(
      () async => Product.listFrom(
        await _http.postNotShowError('/api/shop/product/delete', {'id': p.id}),
      ),
    );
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
