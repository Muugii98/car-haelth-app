import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

class Car with IdEquality {
  @override
  final int id;
  final int generationId;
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
    id: toInt(j['id']),
    generationId: toInt(j['generation_id']),
    vin: '${j['vin'] ?? ''}',
    isDefault: toBool(j['is_default']),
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
      ? jsonList(res['data'], Car.fromJson)
      : null;

  /// Машин бүртгээгүй үеийн түр утга.
  static const none = Car('Машин сонгоогүй', '', '', '');

  String get short => frame.isEmpty ? name : '$name · $frame';
}
