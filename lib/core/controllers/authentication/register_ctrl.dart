import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/auth/app_role_model.dart';
import 'package:lambda/modules/network_util.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  final NetworkUtil _http = Get.find();
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  final shopName = TextEditingController();
  bool hidePassword = true;
  bool agreed = false;
  bool agreeError = false;

  // ---- Эрх сонгох (roles хүснэгтээс: /api/auth/role) ----
  var roles = <AppRole>[];
  bool rolesLoading = true;
  bool rolesFailed = false;
  int? roleId;
  bool roleError = false;

  AppRole? get selectedRole => roles.where((r) => r.id == roleId).firstOrNull;

  /// Дэлгүүр эсвэл засварын газар бол бизнесийн нэр заавал.
  bool get isBusiness => selectedRole?.isBusiness ?? false;

  String get businessLabel =>
      roleId == 5 ? 'Засварын газрын нэр' : 'Дэлгүүрийн нэр';

  @override
  void onInit() {
    super.onInit();
    loadRoles();
  }

  Future<void> loadRoles() async {
    rolesLoading = true;
    rolesFailed = false;
    update();
    final res = await ApiCache.get(_http, '/api/auth/role');
    if (res is Map && res['status'] == true) {
      roles = [for (final r in res['data'] as List) AppRole.fromJson(r as Map)];
      // Нэг л сонголттой бол өөрөө сонгоно; өөрөөр хэрэглэгчийн эрхийг анхдагчаар сонгоно.
      roleId ??= roles.where((r) => r.id == 2).firstOrNull?.id;
    } else {
      rolesFailed = true;
    }
    rolesLoading = false;
    update();
  }

  void setRole(int id) {
    roleId = id;
    roleError = false;
    update();
  }

  String? validateShopName(String? v) =>
      (v == null || v.trim().isEmpty) ? '$businessLabel оруулна уу' : null;

  void toggleEye() {
    hidePassword = !hidePassword;
    update();
  }

  void toggleAgree() {
    agreed = !agreed;
    if (agreed) agreeError = false;
    update();
  }

  String? validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null;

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

  String? validateConfirm(String? v) =>
      v != password.text ? 'Нууц үг таарахгүй байна' : null;

  bool loading = false;

  Future<void> submit() async {
    if (loading) return;
    final ok = formKey.currentState?.validate() ?? false;
    if (!agreed) {
      agreeError = true;
      update();
    }
    if (roleId == null) {
      roleError = true;
      update();
      return;
    }
    if (!ok || !agreed) return;
    loading = true;
    update();
    showLoading();
    final res = await _http.postNotShowError('/api/auth/register', {
      'name': name.text.trim(),
      'phone': phone.text.trim(),
      'password': password.text,
      'role': roleId,
      if (isBusiness) 'shop_name': shopName.text.trim(),
    });
    hideLoading();
    loading = false;
    update();
    if (res is! Map || res['status'] != true) {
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
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Амжилттай бүртгүүллээ'}',
      onClose: () => Get.offAllNamed(appController.homeRoute ?? '/main'),
    );
  }

  void openLogin() => Get.back();

  @override
  void onClose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    confirm.dispose();
    shopName.dispose();
    super.onClose();
  }
}
