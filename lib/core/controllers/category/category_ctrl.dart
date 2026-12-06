import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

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
    CarService.to.removeListener(update);
    search.dispose();
    super.onClose();
  }

  Car get car => CarService.to.activeCar;
  bool get hasCar => CarService.to.hasCar;
  bool filterByCar = true;
  bool loading = true;
  bool failed = false;

  @override
  void onInit() {
    super.onInit();
    // Гаражид машин солигдвол энэ хуудсыг шинэчилнэ.
    CarService.to.addListener(update);
    load();
  }

  Future<void> load({bool force = false}) async {
    try {
      // Машины generation шүүлтүүрт хэрэгтэй тул эхлээд машиныг уншина.
      await _loadCar();
      await _loadCategories(force);
    } catch (e) {
      debugPrint('category load алдаа: $e');
      failed = true;
    } finally {
      loading = false;
      update();
    }
  }

  /// Шүүлтүүрийг хурдан дахин дарахад хуучин хариу шинийг дарахгүйн тулд.
  int _seq = 0;

  Future<void> _loadCategories(bool force) async {
    final seq = ++_seq;
    // "Миний машинд тохирох" идэвхтэй бол машины үеийг (generation) илгээж
    // серверээр шүүлгэнэ.
    final gen = car.generationId;
    final list = Category.listFrom(
      await ApiCache.get(
        _http,
        '/api/category/list',
        params: filterByCar && gen > 0 ? {'generation_id': gen} : null,
        ttl: const Duration(minutes: 5),
        force: force,
      ),
    );
    if (seq != _seq) return; // илүү шинэ хүсэлт явж байна
    failed = list == null;
    if (list != null) categories = list;
  }

  Future<void> _loadCar() => CarService.to.load();

  /// Машины нэрээс үйлдвэрлэгчийг хасна ("Toyota Prius 20" → "Prius 20").
  String get carLabel {
    final words = car.name.split(' · ').first.trim().split(' ');
    return words.length > 1 ? words.skip(1).join(' ') : words.join(' ');
  }

  void open(Category c) => Get.toNamed('/category-detail', arguments: c);

  void toggleFilter() {
    if (!hasCar) {
      Get.toNamed('/add-car');
      return;
    }
    filterByCar = !filterByCar;
    update();
    _loadCategories(false).then((_) => update());
  }
}
