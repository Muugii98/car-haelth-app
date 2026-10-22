import 'package:car_health/core/constants/controllers.dart';
import 'package:lambda/modules/network_util.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final NetworkUtil _http = Get.find();
  final formKey = GlobalKey<FormState>();
  final phone = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;
  void toggleEye() {
    hidePassword = !hidePassword;
    update();
  }

  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Утасны дугаараа оруулна уу';
    if (!RegExp(r'^\d{8}$').hasMatch(v.trim())) {
      return 'Утасны дугаар 8 оронтой байх ёстой';
    }
    return null;
  }

  String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Нууц үгээ оруулна уу';
    if (v.length < 4) return 'Нууц үг дор хаяж 4 тэмдэгттэй байх ёстой';
    return null;
  }

  bool loading = false;

  Future<void> submit() async {
    if (loading || !(formKey.currentState?.validate() ?? false)) return;
    loading = true;
    update();
    showLoading();
    final res = await _http.postNotShowError('/api/auth/login', {
      'phone': phone.text.trim(),
      'password': password.text,
    });
    if (res is! Map || res['status'] != true) {
      hideLoading();
      loading = false;
      update();
      debugPrint('${runtimeType} алдаа: $res');
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        // Backend-ийн мессеж (жишээ нь "Энэ дугаар бүртгэлтэй байна!") байвал доор нь харуулна.
        message: res is Map && '${res['msg'] ?? ''}'.isNotEmpty
            ? '${res['msg']}'
            : null,
      );
      return;
    }
    await appController.loginFromApi(Map<String, dynamic>.from(res));
    // Серверээс ирсэн эрхээр дэлгэц сонгоно (fat-тай адил).
    final route = appController.homeRoute;
    if (route == null) {
      hideLoading();
      loading = false;
      update();
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: 'Энэ эрхээр апп-д нэвтрэх боломжгүй',
      );
      return;
    }
    phone.clear();
    password.clear();
    // Loading нь шинэ хуудас руу шилжихэд хамт хаагдана.
    Get.offAllNamed(route);
    loading = false;
  }

  void openRegister() => Get.toNamed('/register');

  @override
  void onClose() {
    phone.dispose();
    password.dispose();
    super.onClose();
  }
}
