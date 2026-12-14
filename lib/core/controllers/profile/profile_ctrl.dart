import 'dart:async';

import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  static const quickAmounts = [10000, 20000, 50000, 100000];

  final MainController _main = Get.find();
  final NetworkUtil _http = Get.find();
  final amount = TextEditingController();

  void openGarage() => _main.updateTabSelection(MainController.garageIndex);

  Future<void> logout() => appController.confirmLogout();

  void openOrders() => Get.toNamed('/orders');

  /// Бүртгэл устгах: сервер зөвхөн `users.deleted_at`-г бөглөнө, мөр устахгүй.
  /// Устсан бүртгэлээр дахин нэвтрэх боломжгүй.
  Future<void> deleteAccount() async {
    final sure = await confirmDialog(
      title: 'Бүртгэл устгах уу?',
      message:
          'Таны бүртгэл устсан төлөвт орно. Дахин нэвтрэх боломжгүй.\n'
          'Энэ үйлдлийг буцаах боломжгүй.',
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    dynamic res;
    try {
      res = await runWithLoading(
        () => _http.postNotShowError('/api/auth/delete', {}),
      );
    } catch (e) {
      debugPrint('deleteAccount алдаа: $e');
    }
    if (res is! Map || res['status'] != true) {
      await showResultDialog(
        success: false,
        title: 'Алдаа гарлаа',
        message: apiMsg(res),
      );
      return;
    }
    await appController.logout();
    unawaited(Get.offAllNamed('/login'));
    Get.snackbar('Бүртгэл', apiMsg(res) ?? 'Таны бүртгэл устсан байна');
  }

  void pickAmount(int v) {
    amount.text = groupDigits(v);
    amount.selection = TextSelection.collapsed(offset: amount.text.length);
    update();
  }

  int get amountValue => parseMoney(amount.text);

  void topUp() {
    final v = amountValue;
    if (v < 1000) {
      Get.snackbar('Цэнэглэх', 'Хамгийн багадаа 1,000₮ оруулна уу');
      return;
    }
    appController.topUp(v);
    amount.clear();
    popRoute();
  }

  @override
  void onClose() {
    amount.dispose();
    super.onClose();
  }
}
