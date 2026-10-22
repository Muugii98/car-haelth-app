import 'package:car_health/core/utils/time_ago.dart';

class MyRequest {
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
    (j['offers_count'] as num?)?.toInt() ?? 0,
    id: (j['id'] as num?)?.toInt() ?? 0,
    status: '${j['status'] ?? 'open'}',
    car: '${j['car'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<MyRequest>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final r in res['data'] as List) MyRequest.fromJson(r as Map)]
      : null;

  String get age => timeAgo(createdAt);
}
