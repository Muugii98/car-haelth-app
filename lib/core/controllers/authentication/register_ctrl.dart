import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/models/auth/app_role_model.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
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

  // TODO(business-signup): Дэлгүүр, засварын газрыг одоогоор зөвхөн админ панелаас
  // бүртгэнэ (банкны данс аюулгүй байдлын улмаас). Аппаас бүртгүүлэхийг дахин
  // нээх бол true болгоно.
  static const businessSignup = false;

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
      roleId == Roles.repair ? 'Засварын газрын нэр' : 'Дэлгүүрийн нэр';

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
      roles = [
        for (final r in jsonList(res['data'], AppRole.fromJson))
          if (businessSignup || !r.isBusiness) r,
      ];
      // Нэг л сонголттой бол өөрөө сонгоно; өөрөөр хэрэглэгчийн эрхийг анхдагчаар сонгоно.
      roleId ??= roles.where((r) => r.id == Roles.user).firstOrNull?.id;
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
    NetworkUtil.clearExpired();
    loading = true;
    update();
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/auth/register', {
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'password': password.text,
        'role': roleId,
        if (isBusiness) 'shop_name': shopName.text.trim(),
      }),
    );
    loading = false;
    update();
    if (res is! Map || res['status'] != true) {
      debugPrint('$runtimeType алдаа: ${apiMsg(res)}');
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        // Backend-ийн мессеж (жишээ нь "Энэ дугаар бүртгэлтэй байна!") байвал доор нь харуулна.
        message: apiMsg(res),
      );
      return;
    }
    final route = await runWithLoading(() => appController.signIn(res))
        .catchError((Object e) {
          debugPrint('$runtimeType алдаа: $e');
          return null;
        });
    if (route == null) {
      // Бүртгэл үүссэн ч энэ эрхээр апп-д нэвтрэх боломжгүй.
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: 'Энэ эрхээр апп-д нэвтрэх боломжгүй',
      );
      return;
    }
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Амжилттай бүртгүүллээ'}',
      onClose: () => Get.offAllNamed(route),
    );
  }

  void openLogin() => popRoute();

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
