import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';

class AddCustomCarController extends GetxController {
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
    await CarService.to.saveAndOpenGarage(
      Car(
        '${make.text.trim()} ${model.text.trim()}',
        year.text.trim(),
        vin.text.trim(),
        '',
        vin: vin.text.trim(),
      ),
    );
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
