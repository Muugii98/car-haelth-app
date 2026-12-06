import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

class CarGeneration with IdEquality {
  @override
  final int id;

  /// Загвар + үеийн нэр, жишээ нь "Prius 30".
  final String name;
  final List<String> frames;
  final int start, end;
  final String engine, kind;
  const CarGeneration(
    this.name,
    this.frames,
    this.start,
    this.end, {
    this.id = 0,
    this.engine = '',
    this.kind = 'Бензин',
  });

  factory CarGeneration.fromJson(Map j) => CarGeneration(
    '${j['name'] ?? ''}',
    [for (final f in asList(j['frames'])) '$f'],
    toInt(j['year_start']),
    toInt(j['year_end']),
    id: toInt(j['id']),
    engine: '${j['engine'] ?? ''}',
    kind: '${j['fuel_type'] ?? 'Бензин'}',
  );

  String get frameLabel => frames.join(' / ');
  String get years => '$start–$end';
}

class CarModelItem {
  final String name;
  final List<CarGeneration> generations;
  const CarModelItem(this.name, this.generations);

  /// Каталогийг дахин татсан ч ижил нэртэйг ижил гэж үзнэ (сонголт хадгалагдана).
  @override
  bool operator ==(Object other) => other is CarModelItem && other.name == name;

  @override
  int get hashCode => name.hashCode;

  factory CarModelItem.fromJson(Map j) => CarModelItem('${j['name'] ?? ''}', [
    ...jsonList(j['generations'], CarGeneration.fromJson),
  ]);
}

class CarMake {
  final String name;
  final List<CarModelItem> models;
  const CarMake(this.name, this.models);

  /// Каталогийг дахин татсан ч ижил нэртэйг ижил гэж үзнэ (сонголт хадгалагдана).
  @override
  bool operator ==(Object other) => other is CarMake && other.name == name;

  @override
  int get hashCode => name.hashCode;

  factory CarMake.fromJson(Map j) => CarMake('${j['name'] ?? ''}', [
    ...jsonList(j['models'], CarModelItem.fromJson),
  ]);
}
