import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/constants/icon_map.dart';
import 'package:flutter/widgets.dart';

class Part with IdEquality {
  @override
  final int id;
  final String name, hint;
  final IconData icon;
  final bool isPopular;

  /// Байрлал сонгох боломжтой бол жагсаалт (жишээ нь Урд / Хойд).
  final List<String> positions;
  const Part(
    this.name,
    this.hint,
    this.icon, {
    this.id = 0,
    this.positions = const [],
    this.isPopular = false,
  });

  factory Part.fromJson(Map j) => Part(
    '${j['name'] ?? ''}',
    '${j['hint'] ?? ''}',
    iconOf(strOrNull(j['icon'])),
    id: toInt(j['id']),
    positions: [for (final p in asList(j['positions'])) '$p'],
    isPopular: toBool(j['is_popular']),
  );
}
