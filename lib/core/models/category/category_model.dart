import 'package:car_health/core/constants/icon_map.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:flutter/material.dart';

class Category {
  final int id;
  final String name;
  final IconData icon;
  final List<Part> parts;
  const Category(this.name, this.icon, {this.id = 0, this.parts = const []});

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Category>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final c in res['data'] as List) Category.fromJson(c as Map)]
      : null;

  factory Category.fromJson(Map j) => Category(
    '${j['name'] ?? ''}',
    iconOf(j['icon'] as String?),
    id: (j['id'] as num?)?.toInt() ?? 0,
    parts: [
      for (final p in (j['parts'] as List? ?? [])) Part.fromJson(p as Map),
    ],
  );
}
