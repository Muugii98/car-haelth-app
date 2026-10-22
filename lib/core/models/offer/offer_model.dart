import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрээс хүсэлтэд ирүүлсэн үнийн санал (backend: /api/request/offers).
class Offer {
  final int id, shopId;
  final String shop, district, condition, warranty, note, address, phone;

  /// Дэлгүүрийн газрын зургийн байршил (заагаагүй бол null).
  final double? lat, lng;
  final DateTime? createdAt;
  final double rating;

  /// Дэлгүүрийн хавсаргасан барааны зургууд ("/uploads/x.jpg").
  final List<String> images;
  final int price, ratingCount;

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
    this.logo = '',
    this.images = const [],
  });

  factory Offer.fromJson(Map j) {
    final shop = (j['shop'] as Map?) ?? const {};
    return Offer(
      '${shop['name'] ?? ''}',
      (shop['rating'] as num?)?.toDouble() ?? 0,
      '${shop['district'] ?? shop['address'] ?? ''}',
      switch ('${j['condition']}') {
        'new' => 'Шинэ',
        'used' => 'Хуучин',
        _ => '',
      },
      '${j['warranty'] ?? ''}',
      (j['price'] as num?)?.toInt() ?? 0,
      id: (j['id'] as num?)?.toInt() ?? 0,
      note: '${j['note'] ?? ''}',
      shopId: (shop['id'] as num?)?.toInt() ?? 0,
      address: '${shop['address'] ?? ''}',
      phone: '${shop['phone'] ?? ''}',
      lat: (shop['lat'] as num?)?.toDouble(),
      lng: (shop['lng'] as num?)?.toDouble(),
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
      ratingCount: (shop['rating_count'] as num?)?.toInt() ?? 0,
      logo: '${shop['logo'] ?? ''}',
      images: [for (final i in (j['images'] as List? ?? [])) '$i'],
    );
  }

  String get age => timeAgo(createdAt);
}
