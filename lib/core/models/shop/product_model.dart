/// Дэлгүүрийн борлуулдаг сэлбэг (backend: /api/shop/products).
class Product {
  final int id, price, stock;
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
    (j['price'] as num?)?.toInt() ?? 0,
    (j['stock'] as num?)?.toInt() ?? 0,
    id: (j['id'] as num?)?.toInt() ?? 0,
    images: [for (final i in (j['images'] as List? ?? [])) '$i'],
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Product>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final p in res['data'] as List) Product.fromJson(p as Map)]
      : null;
}
