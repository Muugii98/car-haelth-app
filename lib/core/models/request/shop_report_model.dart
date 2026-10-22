/// Дэлгүүрийн тайлан (backend: /api/shop/report).
class ShopReport {
  final int requests, offers, orders, revenue;

  /// Хамгийн их ирсэн хүсэлтүүд: (нэр, тоо).
  final List<(String, int)> top;
  const ShopReport({
    this.requests = 0,
    this.offers = 0,
    this.orders = 0,
    this.revenue = 0,
    this.top = const [],
  });

  factory ShopReport.fromJson(Map j) => ShopReport(
    requests: (j['requests'] as num?)?.toInt() ?? 0,
    offers: (j['offers'] as num?)?.toInt() ?? 0,
    orders: (j['orders'] as num?)?.toInt() ?? 0,
    revenue: (j['revenue'] as num?)?.toInt() ?? 0,
    top: [
      for (final t in (j['top'] as List? ?? []))
        ('${(t as Map)['title']}', (t['count'] as num?)?.toInt() ?? 0),
    ],
  );

  /// Санал → захиалгын хувь.
  int get rate => offers == 0 ? 0 : (orders * 100 / offers).round();
}
