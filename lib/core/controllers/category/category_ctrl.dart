import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

/// Ангилал хуудас: ангилал (/api/category/list) болон идэвхтэй машиныг backend-ээс авна.
class CategoryController extends GetxController {
  final NetworkUtil _http = Get.find();

  var categories = <Category>[];
  final search = TextEditingController();
  String _query = '';

  bool get searching => _query.isNotEmpty;

  /// Хайлтад тохирох ангилал (нэр эсвэл доторх сэлбэгийн нэрээр).
  List<Category> get shownCategories => !searching
      ? categories
      : categories
            .where(
              (c) =>
                  c.name.toLowerCase().contains(_query) ||
                  c.parts.any((p) => p.name.toLowerCase().contains(_query)),
            )
            .toList();

  /// Хайлтад тохирох сэлбэгүүд (дарвал хүсэлтийн дэлгэц нээгдэнэ).
  List<Part> get foundParts => !searching
      ? const []
      : [
          for (final c in categories)
            ...c.parts.where((p) => p.name.toLowerCase().contains(_query)),
        ];

  void onSearch(String v) {
    _query = v.trim().toLowerCase();
    update();
  }

  void pickPart(Part p) => Get.toNamed('/request', arguments: p.name);

  @override
  void onClose() {
    search.dispose();
    super.onClose();
  }

  Car car = Car.none;
  bool hasCar = false;
  bool filterByCar = true;
  bool loading = true;
  bool failed = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool force = false}) async {
    await Future.wait([_loadCategories(force), _loadCar()]);
    loading = false;
    update();
  }

  Future<void> _loadCategories(bool force) async {
    final list = Category.listFrom(
      await ApiCache.get(
        _http,
        '/api/category/list',
        ttl: const Duration(minutes: 5),
        force: force,
      ),
    );
    failed = list == null;
    if (list != null) categories = list;
  }

  Future<void> _loadCar() async {
    final cars = Car.listFrom(await ApiCache.get(_http, '/api/car/list'));
    if (cars == null) return;
    hasCar = cars.isNotEmpty;
    car = cars.isEmpty
        ? Car.none
        : cars.firstWhere((c) => c.isDefault, orElse: () => cars.first);
  }

  String get carLabel =>
      car.name.split(' · ').first.replaceFirst('Toyota ', '');

  void open(Category c) => Get.toNamed('/category-detail', arguments: c);

  void toggleFilter() {
    if (!hasCar) {
      Get.toNamed('/add-car');
      return;
    }
    filterByCar = !filterByCar;
    update();
  }
}
