import 'package:car_health/core/utils/json.dart';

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
    requests: toInt(j['requests']),
    offers: toInt(j['offers']),
    orders: toInt(j['orders']),
    revenue: toInt(j['revenue']),
    top: [
      ...jsonList(j['top'], (t) => ('${t['title'] ?? ''}', toInt(t['count']))),
    ],
  );

  /// Санал → захиалгын хувь.
  int get rate => offers == 0 ? 0 : (orders * 100 / offers).round();
}
