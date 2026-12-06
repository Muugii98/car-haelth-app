import 'dart:async';

import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  static const quickAmounts = [10000, 20000, 50000, 100000];

  final MainController _main = Get.find();
  final amount = TextEditingController();

  void openGarage() => _main.updateTabSelection(MainController.garageIndex);

  Future<void> logout() => appController.confirmLogout();

  void openOrders() => Get.toNamed('/orders');

  /// Tester данс: бодитоор устгахгүй, баталгаажуулах цонх харуулаад гаргана.
  Future<void> deleteAccount() async {
    final sure = await confirmDialog(
      title: 'Бүртгэл устгах уу?',
      message: 'Таны бүх мэдээлэл устах болно. Энэ үйлдлийг буцаах боломжгүй.',
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    await appController.logout();
    unawaited(Get.offAllNamed('/login'));
    Get.snackbar('Бүртгэл', 'Таны бүртгэл устгагдлаа');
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
    Get.back();
  }

  @override
  void onClose() {
    amount.dispose();
    super.onClose();
  }
}
