import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрт ирсэн захиалга (backend: /api/shop/orders).
class ShopOrder {
  final int id, amount;
  final String no, status, title, car, customer, phone, address;

  /// true бол хүргэлттэй, false бол очиж авна.
  final bool delivery;
  final DateTime? createdAt;
  const ShopOrder({
    required this.id,
    required this.no,
    required this.status,
    required this.amount,
    required this.title,
    required this.car,
    required this.customer,
    required this.phone,
    required this.address,
    required this.delivery,
    this.createdAt,
  });

  factory ShopOrder.fromJson(Map j) => ShopOrder(
    id: (j['id'] as num?)?.toInt() ?? 0,
    no: '${j['no'] ?? ''}',
    status: '${j['status'] ?? 'paid'}',
    amount: (j['amount'] as num?)?.toInt() ?? 0,
    title: '${j['title'] ?? 'Сэлбэгийн захиалга'}',
    car: '${j['car'] ?? ''}',
    customer: '${j['customer'] ?? 'Хэрэглэгч'}',
    phone: '${j['phone'] ?? ''}',
    address: '${j['address'] ?? ''}',
    delivery: j['delivery'] == true,
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<ShopOrder>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final o in res['data'] as List) ShopOrder.fromJson(o as Map)]
      : null;

  String get age => timeAgo(createdAt);

  bool get isDone => status == 'delivered' || status == 'cancelled';

  String get statusLabel => switch (status) {
    'paid' => 'Бэлтгэх',
    'shipped' => delivery ? 'Хүргэлтэнд' : 'Бэлэн болсон',
    'delivered' => 'Дууссан',
    'cancelled' => 'Цуцлагдсан',
    _ => 'Төлбөр хүлээгдэж байна',
  };

  /// Дараагийн төлөвт шилжүүлэх (backend-д илгээх) утга, байхгүй бол null.
  String? get nextStatus => switch (status) {
    'paid' => 'shipped',
    'shipped' => 'delivered',
    _ => null,
  };

  /// Дараагийн төлөвт шилжүүлэх товчны текст.
  String? get nextLabel => switch (status) {
    'paid' => delivery ? 'Хүргэлтэнд гаргах' : 'Бэлэн болсон',
    'shipped' => delivery ? 'Хүргэж өгсөн' : 'Хүлээлгэж өгсөн',
    _ => null,
  };
}
