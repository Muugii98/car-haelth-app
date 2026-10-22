class Car {
  final int id, generationId;
  final String name, year, frame, engine, vin;
  final bool isDefault;
  const Car(
    this.name,
    this.year,
    this.frame,
    this.engine, {
    this.id = 0,
    this.generationId = 0,
    this.vin = '',
    this.isDefault = false,
  });

  factory Car.fromJson(Map j) => Car(
    '${j['name'] ?? ''}',
    '${j['year'] ?? ''}',
    '${j['frame'] ?? ''}',
    '${j['engine'] ?? ''}',
    id: j['id'] as int,
    vin: '${j['vin'] ?? ''}',
    isDefault: j['is_default'] == true || j['is_default'] == 1,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'year': year,
    'frame': frame,
    'engine': engine,
    'vin': vin,
    if (generationId > 0) 'generation_id': generationId,
  };

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Car>? listFrom(dynamic res) => res is Map && res['status'] == true
      ? [for (final c in res['data'] as List) Car.fromJson(c as Map)]
      : null;

  /// Машин бүртгээгүй үеийн түр утга.
  static const none = Car('Машин сонгоогүй', '', '', '');

  String get short => frame.isEmpty ? name : '$name · $frame';
}
