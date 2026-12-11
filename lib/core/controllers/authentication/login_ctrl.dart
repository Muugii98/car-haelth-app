import 'dart:async';

import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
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

  bool loading = false;

  Future<void> submit() async {
    if (loading || !(formKey.currentState?.validate() ?? false)) return;
    NetworkUtil.clearExpired();
    loading = true;
    update();
    try {
      // Алдаа (жишээ нь secure storage) гарсан ч loading, товч гацахгүй.
      final route = await runWithLoading(() async {
        final res = await _http.postNotShowError('/api/auth/login', {
          'phone': phone.text.trim(),
          'password': password.text,
        });
        if (res is! Map || res['status'] != true) {
          debugPrint('$runtimeType алдаа: ${apiMsg(res)}');
          throw _LoginError(apiMsg(res));
        }
        // Серверээс ирсэн эрхээр дэлгэц сонгоно; эрхгүй бол session цэвэрлэгдэнэ.
        final route = await appController.signIn(res);
        if (route == null) {
          throw const _LoginError('Энэ эрхээр апп-д нэвтрэх боломжгүй');
        }
        return route;
      });
      phone.clear();
      password.clear();
      unawaited(Get.offAllNamed(route));
    } on _LoginError catch (e) {
      // Backend-ийн мессеж (жишээ нь "Нууц үг буруу") байвал доор нь харуулна.
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: e.message,
      );
    } catch (e) {
      debugPrint('$runtimeType алдаа: $e');
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
    } finally {
      loading = false;
      update();
    }
  }

  void openRegister() => Get.toNamed('/register');

  @override
  void onClose() {
    phone.dispose();
    password.dispose();
    super.onClose();
  }
}

/// Нэвтрэлт амжилтгүй: хэрэглэгчид харуулах мессежтэй.
class _LoginError implements Exception {
  final String? message;
  const _LoginError(this.message);
}
