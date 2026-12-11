import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрээс хүсэлтэд ирүүлсэн үнийн санал (backend: /api/request/offers).
/// Хэрэглэгч санал сонгож баталгаажуулахаас өмнө backend дэлгүүрийн нэр, утас, хаяг,
/// logo, байршлыг илгээхгүй: [shop] нь "Дэлгүүр A" гэх мэт нууцалсан нэр байна.
/// Холбоо барих болон дансны мэдээлэл захиалга үүссэний дараа `OrderDetail`-ээр ирнэ.
class Offer with IdEquality {
  @override
  final int id;
  final int shopId;
  final String shop, district, condition, warranty, note, address, phone;

  /// Дэлгүүрийн газрын зургийн байршил (заагаагүй бол null).
  final double? lat, lng;
  final DateTime? createdAt;
  final double rating;

  /// Дэлгүүрийн хавсаргасан барааны зургууд ("/uploads/x.jpg").
  final List<String> images;
  final int price, ratingCount;

  /// Дэлгүүрийн дууссан захиалгын тоо.
  final int salesCount;

  /// Энэ саналаар үүссэн захиалга (сонгоогүй бол null).
  final int? orderId;

  /// Дэлгүүрийн logo: "/uploads/x.jpg" (серверийн зам) эсвэл asset зам. Хоосон бол өгөгдмөл дүрс.
  final String logo;
  const Offer(
    this.shop,
    this.rating,
    this.district,
    this.condition,
    this.warranty,
    this.price, {
    this.id = 0,
    this.note = '',
    this.shopId = 0,
    this.address = '',
    this.phone = '',
    this.lat,
    this.lng,
    this.createdAt,
    this.ratingCount = 0,
    this.salesCount = 0,
    this.orderId,
    this.logo = '',
    this.images = const [],
  });

  factory Offer.fromJson(Map j) {
    final shop = jsonMap(j['shop']);
    return Offer(
      '${shop['name'] ?? ''}',
      toDouble(shop['rating']),
      '${shop['district'] ?? shop['address'] ?? ''}',
      switch ('${j['condition']}') {
        'new' => 'Шинэ',
        'used' => 'Хуучин',
        _ => '',
      },
      '${j['warranty'] ?? ''}',
      toInt(j['price']),
      id: toInt(j['id']),
      note: '${j['note'] ?? ''}',
      shopId: toInt(shop['id']),
      address: '${shop['address'] ?? ''}',
      phone: '${shop['phone'] ?? ''}',
      lat: toDoubleOrNull(shop['lat']),
      lng: toDoubleOrNull(shop['lng']),
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
      ratingCount: toInt(shop['rating_count']),
      salesCount: toInt(shop['sales_count']),
      orderId: j['order_id'] == null ? null : toInt(j['order_id']),
      logo: '${shop['logo'] ?? ''}',
      images: [for (final i in asList(j['images'])) '$i'],
    );
  }

  String get age => timeAgo(createdAt);

  /// "12 борлуулалт" / "Борлуулалт байхгүй".
  String get salesLabel =>
      salesCount > 0 ? '$salesCount борлуулалт' : 'Борлуулалт байхгүй';

  /// Энэ саналыг сонгож захиалга үүссэн эсэх.
  bool get ordered => orderId != null && orderId! > 0;
}
