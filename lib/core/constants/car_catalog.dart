import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/car/car_catalog_model.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Машины каталог: үйлдвэрлэгч → загвар → үе. Backend-ээс (`/api/car/catalog`) ачаална.
var carCatalog = <CarMake>[];

/// Каталогийг серверээс татаж [carCatalog]-д хадгална. Амжилттай (мөн хоосон биш) эсэхийг буцаана.
Future<bool> loadCarCatalog({bool force = false}) async {
  // Каталог бараг өөрчлөгддөггүй тул 10 минут кэшлэнэ.
  final res = await ApiCache.get(
    Get.find<NetworkUtil>(),
    '/api/car/catalog',
    ttl: const Duration(minutes: 10),
    force: force,
  );
  if (res is! Map || res['status'] != true) return false;
  carCatalog = [...jsonList(res['data'], CarMake.fromJson)];
  return carCatalog.isNotEmpty;
}

class VinMatch {
  final CarMake make;
  final CarGeneration gen;
  final String frame;
  const VinMatch(this.make, this.gen, this.frame);
}

/// Рамын дугаараас (жишээ нь "ZVW30-1234567") үеийг танина.
VinMatch? matchVin(String input) {
  final v = input.trim().toUpperCase();
  if (v.length < 5) return null;
  for (final make in carCatalog) {
    for (final model in make.models) {
      for (final gen in model.generations) {
        for (final f in gen.frames) {
          if (v.startsWith(f)) return VinMatch(make, gen, f);
        }
      }
    }
  }
  return null;
}
