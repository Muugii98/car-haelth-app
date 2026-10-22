import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

/// Гаражийн хуудас: машинуудыг backend-ээс (/api/car/*) авч, идэвхтэй машиныг сонгоно.
class GarageController extends GetxController {
  final NetworkUtil _http = Get.find();

  var cars = <Car>[];
  int active = 0;
  bool loading = true;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    _apply(await ApiCache.get(_http, '/api/car/list'));
    loading = false;
    update();
  }

  bool _apply(dynamic res) {
    final list = Car.listFrom(res);
    if (list == null) return false;
    cars = list;
    final i = cars.indexWhere((c) => c.isDefault);
    active = i < 0 ? 0 : i;
    update();
    return true;
  }

  void openAddCar() => Get.toNamed('/add-car');

  Future<void> select(int i) async {
    if (i == active) return;
    showLoading();
    final ok = _apply(
      await _http.postNotShowError('/api/car/default', {'id': cars[i].id}),
    );
    hideLoading();
    if (!ok) await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  Future<void> remove(int i) async {
    final sure = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: C.card,
        title: const Text('Машин устгах уу?'),
        content: Text(cars[i].name, style: const TextStyle(color: C.muted)),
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
    showLoading();
    final ok = _apply(
      await _http.postNotShowError('/api/car/delete', {'id': cars[i].id}),
    );
    hideLoading();
    if (!ok) await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }
}
