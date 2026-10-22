import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрт ирсэн хэрэглэгчийн хүсэлт (backend: /api/shop/requests).
class ShopRequest {
  final int id;
  final String car, title, status, customer, location, note;

  /// Машины дэлгэрэнгүй: он, рам, хөдөлгүүр, VIN.
  final String carYear, carFrame, carEngine, carVin;

  /// Зургийн замууд ("/uploads/x.jpg").
  final List<String> photos;

  /// Миний илгээсэн саналын үнэ ба төлөв (санал илгээсэн бол).
  final int? offerPrice;
  final String? offerStatus;
  final DateTime? createdAt;
  const ShopRequest(
    this.car,
    this.title,
    this.status, {
    this.id = 0,
    this.customer = 'Хэрэглэгч',
    this.location = '',
    this.note = '',
    this.carYear = '',
    this.carFrame = '',
    this.carEngine = '',
    this.carVin = '',
    this.photos = const [],
    this.offerPrice,
    this.offerStatus,
    this.createdAt,
  });

  factory ShopRequest.fromJson(Map j) {
    final photos = [for (final p in (j['photos'] as List? ?? [])) '$p'];
    final cond = switch ('${j['condition']}') {
      'new' => 'Шинэ',
      'used' => 'Хуучин',
      _ => 'Аль нь ч',
    };
    final offer = j['my_offer'] as Map?;
    final car = (j['car_info'] as Map?) ?? const {};
    String s(Object? v) => '${v ?? ''}';
    return ShopRequest(
      '${j['car'] ?? ''}',
      '${j['title'] ?? ''}',
      photos.isEmpty ? cond : '$cond · ${photos.length} зураг',
      id: (j['id'] as num?)?.toInt() ?? 0,
      customer: '${j['customer'] ?? 'Хэрэглэгч'}',
      location: '${j['location'] ?? ''}',
      note: '${j['note'] ?? ''}',
      carYear: s(car['year']),
      carFrame: s(car['frame']),
      carEngine: s(car['engine']),
      carVin: s(car['vin']),
      photos: photos,
      offerPrice: (offer?['price'] as num?)?.toInt(),
      offerStatus: offer?['status'] as String?,
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    );
  }

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<ShopRequest>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final r in res['data'] as List) ShopRequest.fromJson(r as Map)]
      : null;

  String get age => timeAgo(createdAt);
}
