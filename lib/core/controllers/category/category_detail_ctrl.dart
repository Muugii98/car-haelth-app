import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';

class CategoryDetailController extends GetxController {
  final Category category = Get.arguments as Category;
  final search = TextEditingController();
  int selected = 0;
  int position = 0;

  String get carShort =>
      CarService.to.hasCar ? CarService.to.activeCar.short : '';

  Future<void> _loadCar() async {
    if (!CarService.to.loaded) await CarService.to.load();
    update();
  }

  List<Part> get all => category.parts;

  List<Part> get parts {
    final q = search.text.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _loadCar();
    search.addListener(() {
      selected = 0;
      position = 0;
      update();
    });
  }

  void select(int i) {
    if (selected == i) return;
    selected = i;
    position = 0;
    update();
  }

  void setPosition(int i) {
    position = i;
    update();
  }

  void proceed() {
    final list = parts;
    if (list.isEmpty) return;
    final p = list[selected];
    final name = p.positions.isEmpty
        ? p.name
        : '${p.name}, ${p.positions[position].toLowerCase()}';
    Get.toNamed('/request', arguments: name);
  }

  void writeOwn() => Get.toNamed('/request');

  @override
  void onClose() {
    search.dispose();
    super.onClose();
  }
}
