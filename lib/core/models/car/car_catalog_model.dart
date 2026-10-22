class CarGeneration {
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
    [for (final f in (j['frames'] as List? ?? [])) '$f'],
    (j['year_start'] as num?)?.toInt() ?? 0,
    (j['year_end'] as num?)?.toInt() ?? 0,
    id: (j['id'] as num?)?.toInt() ?? 0,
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

  factory CarModelItem.fromJson(Map j) => CarModelItem('${j['name'] ?? ''}', [
    for (final g in (j['generations'] as List? ?? []))
      CarGeneration.fromJson(g as Map),
  ]);
}

class CarMake {
  final String name;
  final List<CarModelItem> models;
  const CarMake(this.name, this.models);

  factory CarMake.fromJson(Map j) => CarMake('${j['name'] ?? ''}', [
    for (final m in (j['models'] as List? ?? []))
      CarModelItem.fromJson(m as Map),
  ]);
}
