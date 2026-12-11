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

  /// Одоо ч үйлдвэрлэгдэж байгаа үе (`year_end` хоосон ирсэн).
  final bool ongoing;
  const CarGeneration(
    this.name,
    this.frames,
    this.start,
    this.end, {
    this.id = 0,
    this.engine = '',
    this.kind = 'Бензин',
    this.ongoing = false,
  });

  factory CarGeneration.fromJson(Map j) {
    final start = toInt(j['year_start']);
    final end = toIntOrNull(j['year_end']);
    // `year_end` хоосон (эсвэл эхлэлээс бага) бол одоо ч үйлдвэрлэгдэж байна:
    // 0 гэж уншвал он "1008" гэх мэт болж, оны жагсаалт хоосордог байсан.
    final ongoing = end == null || end < start;
    return CarGeneration(
      '${j['name'] ?? ''}',
      [for (final f in asList(j['frames'])) '$f'],
      start,
      ongoing ? DateTime.now().year : end,
      id: toInt(j['id']),
      engine: '${j['engine'] ?? ''}',
      kind: '${j['fuel_type'] ?? 'Бензин'}',
      ongoing: ongoing,
    );
  }

  String get frameLabel => frames.join(' / ');
  String get years => ongoing ? '$start–одоо' : '$start–$end';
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
