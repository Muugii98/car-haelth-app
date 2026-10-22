import 'package:car_health/core/constants/icon_map.dart';
import 'package:flutter/widgets.dart';

class Part {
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
    iconOf(j['icon'] as String?),
    id: (j['id'] as num?)?.toInt() ?? 0,
    positions: [for (final p in (j['positions'] as List? ?? [])) '$p'],
    isPopular: j['is_popular'] == true,
  );
}
