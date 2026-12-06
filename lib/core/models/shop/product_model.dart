import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

/// Дэлгүүрийн борлуулдаг сэлбэг (backend: /api/shop/products).
class Product with IdEquality {
  @override
  final int id;
  final int price, stock;
  final String name, car;

  /// Барааны зургууд ("/uploads/x.jpg").
  final List<String> images;
  const Product(
    this.name,
    this.car,
    this.price,
    this.stock, {
    this.id = 0,
    this.images = const [],
  });

  factory Product.fromJson(Map j) => Product(
    '${j['name'] ?? ''}',
    '${j['car'] ?? ''}',
    toInt(j['price']),
    toInt(j['stock']),
    id: toInt(j['id']),
    images: [for (final i in asList(j['images'])) '$i'],
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Product>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], Product.fromJson)
      : null;
}
