import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/ui/views/profile/address_map_page.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lambda/modules/network_util.dart';

class ShopInfoController extends GetxController {
  final NetworkUtil _http = Get.find();
  final formKey = GlobalKey<FormState>();
  final shop = TextEditingController(text: appController.shopName);
  final address = TextEditingController(text: appController.shopAddress);
  final contact = TextEditingController(text: appController.userName);

  /// Холбоо барих утас (нэвтрэх утаснаас тусдаа). Хоосон бол нэвтрэх утас харагдана.
  final contactPhone = TextEditingController(
    text: appController.shopContactPhone,
  );
  final description = TextEditingController(
    text: appController.shopDescription,
  );

  String? logoPath = appController.shopLogoPath;

  double? lat = appController.shopLat;
  double? lng = appController.shopLng;

  /// Газрын зураг нээж дэлгүүрийн байршил сонгуулна; хаяг, lat/lng-ийг бөглөнө.
  Future<void> pickOnMap() async {
    final pick = await Get.to<AddressPick>(
      () => AddressMapPage(lat: lat, lng: lng, initialAddress: address.text),
      fullscreenDialog: true,
    );
    if (pick == null) return;
    lat = pick.lat;
    lng = pick.lng;
    address.text = pick.address;
    formKey.currentState?.validate();
  }

  Future<void> pickLogo(ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (f == null) return;
      logoPath = f.path;
      update();
    } catch (_) {
      Get.snackbar('Лого', 'Зураг сонгож чадсангүй');
    }
  }

  void removeLogo() {
    logoPath = null;
    update();
  }

  String? validateShop(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Дэлгүүрийн нэрээ оруулна уу' : null;

  String? validateAddress(String? v) => (v == null || v.trim().isEmpty)
      ? 'Газрын зургаас байршлаа сонгоно уу'
      : null;

  String? validateContact(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null;

  String? validateContactPhone(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null; // заавал биш
    return RegExp(r'^\d{8}$').hasMatch(t)
        ? null
        : 'Утасны дугаар 8 оронтой байх ёстой';
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    showLoading();
    var logo = logoPath;
    if (logo != null && !isRemote(logo)) {
      logo = await uploadImage(logo);
      if (logo == null) return _fail();
    }
    final res = await _http.postNotShowError('/api/profile/update', {
      'name': contact.text.trim(),
      'shop_name': shop.text.trim(),
      'shop_address': address.text.trim(),
      'shop_phone': contactPhone.text.trim(),
      if (lat != null && lng != null) ...{'shop_lat': lat, 'shop_lng': lng},
      'shop_description': description.text.trim(),
      'logo': logo ?? '',
    });
    if (res is! Map || res['status'] != true) return _fail();
    await appController.saveUserFromApi(res['data'] as Map);
    hideLoading();
    Get.back();
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Амжилттай хадгаллаа'}',
    );
  }

  Future<void> _fail() async {
    hideLoading();
    await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  @override
  void onClose() {
    shop.dispose();
    address.dispose();
    contact.dispose();
    description.dispose();
    contactPhone.dispose();
    super.onClose();
  }
}
