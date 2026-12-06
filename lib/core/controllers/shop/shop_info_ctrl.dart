import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/profile/address_model.dart';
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

  double? lat = appController.shopLat;
  double? lng = appController.shopLng;

  /// Газрын зураг нээж дэлгүүрийн байршил сонгуулна; хаяг, lat/lng-ийг бөглөнө.
  Future<void> pickOnMap() async {
    final pick = await Get.toNamed<AddressPick>(
      '/address-map',
      arguments: {'lat': lat, 'lng': lng, 'address': address.text},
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
