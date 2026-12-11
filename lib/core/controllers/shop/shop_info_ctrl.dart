import 'dart:async';

import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/core/models/shop/bank_request_model.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ShopInfoController extends GetxController {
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

  final NetworkUtil _http = Get.find();

  /// Сүүлийн данс солих хүсэлт (байхгүй бол null). Данс энэ хуудаснаас шууд
  /// засагдахгүй: хүсэлт илгээж, админ баталсны дараа солигдоно.
  BankRequest? bankRequest;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadBankRequest());
  }

  Future<void> loadBankRequest() async {
    final r = await _http.getWithStatus('/api/shop/bank-request');
    final data = r.data;
    if (data is! Map || data['status'] != true) return;
    bankRequest = BankRequest.fromJson(data['data']);
    // Админ баталсан бол апп дахь (хадгалсан) дансыг серверийнхээр шинэчилнэ.
    if (bankRequest?.status == 'approved' &&
        bankRequest!.bankAccount != appController.shopBankAccount) {
      await _refreshMe();
    }
    if (!isClosed) update();
  }

  Future<void> _refreshMe() async {
    final me = await _http.getWithStatus('/api/auth/me');
    final d = me.data;
    if (d is Map && d['status'] == true && d['data'] is Map) {
      await appController.saveUserFromApi(d['data'] as Map);
    }
  }

  /// Данс солих (эсвэл анх бүртгүүлэх) хүсэлт илгээнэ. Амжилттай бол true.
  Future<bool> sendBankRequest({
    required String bankName,
    required String bankAccount,
    required String bankAccountName,
    String note = '',
  }) async {
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/shop/bank-request', {
        'bank_name': bankName.trim(),
        'bank_account': bankAccount.trim(),
        'bank_account_name': bankAccountName.trim(),
        'note': note.trim(),
      }),
    );
    if (res is! Map || res['status'] != true) {
      await showResultDialog(
        success: false,
        title: 'Хүсэлт илгээгдсэнгүй',
        message: apiMsg(res),
      );
      return false;
    }
    bankRequest = BankRequest.fromJson(res['data']);
    update();
    return true;
  }

  /// Хүлээгдэж буй хүсэлтээ цуцална.
  Future<void> cancelBankRequest() async {
    final ok = await confirmDialog(
      title: 'Хүсэлтээ цуцлах уу?',
      message: 'Таны одоогийн данс хэвээр үлдэнэ.',
      confirmLabel: 'Цуцлах',
      danger: true,
    );
    if (!ok) return;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/shop/bank-request/cancel', {}),
    );
    if (res is! Map || res['status'] != true) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return;
    }
    bankRequest = BankRequest.fromJson(res['data']);
    update();
  }

  double? lat = appController.shopLat;
  double? lng = appController.shopLng;

  /// Газрын зураг нээж дэлгүүрийн байршил сонгуулна; хаяг, lat/lng-ийг бөглөнө.
  Future<void> pickOnMap() async {
    final pick = await Get.toNamed<AddressPick>(
      '/address-map',
      arguments: {
        'lat': lat,
        'lng': lng,
        'address': address.text,
        'title': '${appController.businessOf} байршил',
      },
    );
    if (pick == null) return;
    lat = pick.lat;
    lng = pick.lng;
    address.text = pick.address;
    formKey.currentState?.validate();
  }

  Future<void> pickLogo(ImageSource source) async {
    final path = await pickImagePath(source, maxWidth: 800, errorTitle: 'Лого');
    if (path == null) return;
    logoPath = path;
    update();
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

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await appController.updateProfile(
      image: logoPath,
      body: (logo) => {
        'name': contact.text.trim(),
        'shop_name': shop.text.trim(),
        'shop_address': address.text.trim(),
        'shop_phone': contactPhone.text.trim(),
        if (lat != null && lng != null) ...{'shop_lat': lat, 'shop_lng': lng},
        'shop_description': description.text.trim(),
        // Данс энд илгээгдэхгүй — зөвхөн данс солих хүсэлтээр (админ батална).
        'logo': logo,
      },
    );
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
