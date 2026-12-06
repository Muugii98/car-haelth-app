import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/time_ago.dart';

class MyRequest with IdEquality {
  @override
  final int id;
  final String title, status, car;
  final int offers;
  final DateTime? createdAt;
  const MyRequest(
    this.title,
    this.offers, {
    this.id = 0,
    this.status = 'open',
    this.car = '',
    this.createdAt,
  });

  factory MyRequest.fromJson(Map j) => MyRequest(
    '${j['title'] ?? ''}',
    toInt(j['offers_count']),
    id: toInt(j['id']),
    status: '${j['status'] ?? 'open'}',
    car: '${j['car'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<MyRequest>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], MyRequest.fromJson)
      : null;

  String get age => timeAgo(createdAt);
}
