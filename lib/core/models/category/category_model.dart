import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/constants/icon_map.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:car_health/material.dart';

class Category with IdEquality {
  @override
  final int id;
  final String name;
  final IconData icon;
  final List<Part> parts;
  const Category(this.name, this.icon, {this.id = 0, this.parts = const []});

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Category>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], Category.fromJson)
      : null;

  factory Category.fromJson(Map j) => Category(
    '${j['name'] ?? ''}',
    iconOf(strOrNull(j['icon'])),
    id: toInt(j['id']),
    parts: [...jsonList(j['parts'], Part.fromJson)],
  );
}
