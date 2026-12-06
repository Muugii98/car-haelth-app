import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

/// Хэрэглэгчийн захиалга (backend: /api/order/list).
class Order with IdEquality {
  @override
  final int id;
  final int amount;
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
    id: toInt(j['id']),
    no: '${j['no'] ?? ''}',
    status: '${j['status'] ?? 'pending'}',
    paymentStatus: '${j['payment_status'] ?? 'unpaid'}',
    amount: toInt(j['amount']),
    title: '${j['title'] ?? 'Сэлбэгийн захиалга'}',
    shop: '${jsonMap(j['shop'])['name'] ?? ''}',
    address: '${j['address'] ?? ''}',
    shopPhone: '${jsonMap(j['shop'])['phone'] ?? ''}'.trim(),
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Order>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], Order.fromJson)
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
