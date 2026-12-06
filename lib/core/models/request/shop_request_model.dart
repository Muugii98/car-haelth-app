import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрт ирсэн хэрэглэгчийн хүсэлт (backend: /api/shop/requests).
class ShopRequest with IdEquality {
  @override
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
    final photos = [for (final p in asList(j['photos'])) '$p'];
    final cond = switch ('${j['condition']}') {
      'new' => 'Шинэ',
      'used' => 'Хуучин',
      _ => 'Аль нь ч',
    };
    final offer = mapOrNull(j['my_offer']);
    final car = jsonMap(j['car_info']);
    String s(Object? v) => '${v ?? ''}';
    return ShopRequest(
      '${j['car'] ?? ''}',
      '${j['title'] ?? ''}',
      photos.isEmpty ? cond : '$cond · ${photos.length} зураг',
      id: toInt(j['id']),
      customer: '${j['customer'] ?? 'Хэрэглэгч'}',
      location: '${j['location'] ?? ''}',
      note: '${j['note'] ?? ''}',
      carYear: s(car['year']),
      carFrame: s(car['frame']),
      carEngine: s(car['engine']),
      carVin: s(car['vin']),
      photos: photos,
      offerPrice: toIntOrNull(offer?['price']),
      offerStatus: strOrNull(offer?['status']),
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    );
  }

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<ShopRequest>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], ShopRequest.fromJson)
      : null;

  String get age => timeAgo(createdAt);
}
