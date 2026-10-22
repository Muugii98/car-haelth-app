import 'package:car_health/core/constants/car_catalog.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/models/car/car_catalog_model.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

class AddCarController extends GetxController {
  final NetworkUtil _http = Get.find();

  static const stepTitles = ['Үйлдвэрлэгч', 'Загвар', 'Үе', 'Он'];

  int tab = 0; // 0 = рамын дугаараар, 1 = жагсаалтаас

  // --- Рамын дугаараар ---
  final vin = TextEditingController();
  VinMatch? match;
  int? vinYear;

  // --- Жагсаалтаас ---
  int step = 0;
  CarMake? make;
  CarModelItem? model;
  CarGeneration? gen;
  int? year;

  bool catalogLoading = true;
  bool catalogFailed = false;

  @override
  void onInit() {
    super.onInit();
    vin.addListener(_onVin);
    loadCatalog();
  }

  Future<void> loadCatalog() async {
    catalogLoading = true;
    catalogFailed = false;
    update();
    catalogFailed = !await loadCarCatalog();
    catalogLoading = false;
    update();
  }

  void _onVin() {
    final m = matchVin(vin.text);
    if (m?.gen != match?.gen) {
      match = m;
      vinYear = m == null ? null : m.gen.start + (m.gen.end - m.gen.start) ~/ 2;
    }
    update();
  }

  void setTab(int i) {
    tab = i;
    update();
  }

  void setVinYear(int? y) {
    vinYear = y;
    update();
  }

  List<int> yearsOf(CarGeneration g) => [
    for (var y = g.end; y >= g.start; y--) y,
  ];

  // --- Жагсаалтын алхмууд ---
  bool get canContinue => switch (step) {
    0 => make != null,
    1 => model != null,
    2 => gen != null,
    _ => year != null,
  };

  String? stepValue(int i) => switch (i) {
    0 => make?.name,
    1 => model?.name,
    2 => gen?.name.replaceFirst('${model?.name} ', ''),
    _ => year?.toString(),
  };

  void goStep(int i) {
    if (i < step) {
      step = i;
      update();
    }
  }

  void pickMake(CarMake m) {
    if (make != m) {
      make = m;
      model = null;
      gen = null;
      year = null;
    }
    update();
  }

  void pickModel(CarModelItem m) {
    if (model != m) {
      model = m;
      gen = null;
      year = null;
    }
    update();
  }

  void pickGen(CarGeneration g) {
    if (gen != g) {
      gen = g;
      year = null;
    }
    update();
  }

  void pickYear(int y) {
    year = y;
    update();
  }

  bool get isLastStep => tab == 1 && step == 3;

  String get buttonLabel => tab == 0
      ? 'Машин нэмэх'
      : isLastStep
      ? 'Машин нэмэх'
      : 'Үргэлжлүүлэх';

  bool get buttonEnabled =>
      tab == 0 ? (match != null && vinYear != null) : canContinue;

  void submit() {
    if (!buttonEnabled) return;
    if (tab == 0) {
      final m = match!;
      _save(
        Car(
          '${m.make.name} ${m.gen.name}',
          '$vinYear',
          m.frame,
          m.gen.engine,
          generationId: m.gen.id,
          vin: vin.text.trim(),
        ),
      );
    } else if (isLastStep) {
      _save(
        Car(
          '${make!.name} ${gen!.name}',
          '$year',
          gen!.frameLabel,
          gen!.engine,
          generationId: gen!.id,
        ),
      );
    } else {
      step++;
      update();
    }
  }

  void openCustom() => Get.toNamed('/add-car-custom');

  Future<void> _save(Car c) async {
    showLoading();
    final res = await _http.postNotShowError('/api/car/save', c.toJson());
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
    vin.dispose();
    super.onClose();
  }
}
