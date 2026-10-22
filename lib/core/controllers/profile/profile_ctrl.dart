import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  static const quickAmounts = [10000, 20000, 50000, 100000];

  final MainController _main = Get.find();
  final amount = TextEditingController();

  void openGarage() => _main.updateTabSelection(MainController.garageIndex);

  void logout() {
    appController.logout();
    Get.offAllNamed('/login');
  }

  void openOrders() => Get.toNamed('/orders');

  /// Tester данс: бодитоор устгахгүй, баталгаажуулах цонх харуулаад гаргана.
  Future<void> deleteAccount() async {
    final sure = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: C.card,
        title: const Text('Бүртгэл устгах уу?'),
        content: const Text(
          'Таны бүх мэдээлэл устах болно. Энэ үйлдлийг буцаах боломжгүй.',
          style: TextStyle(color: C.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Болих', style: TextStyle(color: C.muted)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Устгах',
              style: TextStyle(color: Color(0xFFFF5C5C)),
            ),
          ),
        ],
      ),
    );
    if (sure != true) return;
    logout();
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
