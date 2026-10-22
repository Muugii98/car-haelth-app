import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

class AddCustomCarController extends GetxController {
  final NetworkUtil _http = Get.find();
  final formKey = GlobalKey<FormState>();
  final make = TextEditingController();
  final model = TextEditingController();
  final year = TextEditingController();
  final vin = TextEditingController();

  String? required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Заавал бөглөнө' : null;

  String? validateYear(String? v) {
    if (v == null || v.trim().isEmpty) return 'Заавал бөглөнө';
    final y = int.tryParse(v.trim());
    if (y == null || y < 1950 || y > DateTime.now().year + 1) {
      return 'Он буруу байна';
    }
    return null;
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    showLoading();
    final res = await _http.postNotShowError(
      '/api/car/save',
      Car(
        '${make.text.trim()} ${model.text.trim()}',
        year.text.trim(),
        vin.text.trim(),
        '',
        vin: vin.text.trim(),
      ).toJson(),
    );
    final ok = res is Map && res['status'] == true;
    hideLoading();
    if (!ok) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    Get.until((r) => r.isFirst);
    Get.find<MainController>().updateTabSelection(MainController.garageIndex);
  }

  @override
  void onClose() {
    make.dispose();
    model.dispose();
    year.dispose();
    vin.dispose();
    super.onClose();
  }
}
