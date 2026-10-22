/// Хэрэглэгчийн захиалга (backend: /api/order/list).
class Order {
  final int id, amount;
  final String no, status, paymentStatus, title, shop, address, shopPhone;
  final DateTime? createdAt;
  const Order({
    required this.id,
    required this.no,
    required this.status,
    required this.paymentStatus,
    required this.amount,
    required this.title,
    required this.shop,
    required this.address,
    this.shopPhone = '',
    this.createdAt,
  });

  factory Order.fromJson(Map j) => Order(
    id: (j['id'] as num?)?.toInt() ?? 0,
    no: '${j['no'] ?? ''}',
    status: '${j['status'] ?? 'pending'}',
    paymentStatus: '${j['payment_status'] ?? 'unpaid'}',
    amount: (j['amount'] as num?)?.toInt() ?? 0,
    title: '${j['title'] ?? 'Сэлбэгийн захиалга'}',
    shop: '${(j['shop'] as Map?)?['name'] ?? ''}',
    address: '${j['address'] ?? ''}',
    shopPhone: '${(j['shop'] as Map?)?['phone'] ?? ''}'.trim(),
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Order>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? [for (final o in res['data'] as List) Order.fromJson(o as Map)]
      : null;

  bool get cancelled => status == 'cancelled';

  /// Дууссан эсвэл цуцлагдсан бол "Дууссан" табд орно.
  bool get isDone => status == 'delivered' || cancelled;

  /// Явцын алхам: 0 = төлбөр хүлээгдэж буй, 1 = бэлтгэж байна, 2 = хүргэлтэнд, 4 = бүгд дууссан.
  int get step => switch (status) {
    'paid' => 1,
    'shipped' => 2,
    'delivered' => 4,
    _ => 0,
  };
}
