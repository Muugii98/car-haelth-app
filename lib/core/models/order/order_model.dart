import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

/// Хэрэглэгчийн захиалга (backend: /api/order/list).
/// Шууд шилжүүлгийн урсгал ([OrderStatus]): pending → paid_by_user → confirmed_paid →
/// (хүргэлттэй бол) shipped → completed. Очиж авах бол confirmed_paid → completed.
/// Хуучин захиалгууд: paid → shipped → delivered.
class Order with IdEquality {
  @override
  final int id;
  final int amount;
  final String no, status, paymentStatus, title, shop, address, shopPhone;

  /// Гүйлгээний утга (CH-48213). Хуучин захиалгад хоосон.
  final String referenceCode;
  final DateTime? createdAt;

  /// Хэрэглэгчийн өгсөн үнэлгээ (1–5). Өгөөгүй бол null.
  final int? reviewRating;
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
    this.referenceCode = '',
    this.createdAt,
    this.reviewRating,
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
    referenceCode: '${j['reference_code'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    reviewRating: toIntOrNull(j['review_rating']),
  );

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<Order>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], Order.fromJson)
      : null;

  bool get cancelled => status == 'cancelled';

  /// Дууссан эсвэл цуцлагдсан бол "Дууссан" табд орно.
  bool get isDone =>
      status == 'delivered' || status == OrderStatus.completed || cancelled;

  /// Бараагаа хүлээн авсан, үнэлгээ өгөөгүй бол үнэлгээ өгч болно.
  bool get canReview =>
      OrderStatus.reviewable.contains(status) && reviewRating == null;

  /// Дэлгүүрийн данс руу шууд шилжүүлэх урсгалын захиалга эсэх.
  bool get isTransfer =>
      referenceCode.isNotEmpty || OrderStatus.transfer.contains(status);

  /// Явцын алхам.
  /// Хуучин: 0 = төлбөр хүлээгдэж буй, 1 = бэлтгэж байна, 2 = хүргэлтэнд, 4 = бүгд дууссан.
  /// Шилжүүлэг: 1 = төлбөр шилжүүлэх, 2 = дэлгүүр баталгаажуулах, 3 = бараа авах, 4 = дууссан.
  int get step => isTransfer
      ? OrderStatus.step(status)
      : switch (status) {
          'paid' => 1,
          'shipped' => 2,
          'delivered' => 4,
          _ => 0,
        };
}

/// Шууд шилжүүлгийн захиалгын төлвүүд (backend: App\Support\OrderFlow).
class OrderStatus {
  OrderStatus._();

  static const pending = 'pending';
  static const paidByUser = 'paid_by_user';
  static const confirmedPaid = 'confirmed_paid';
  static const shipped = 'shipped';
  static const completed = 'completed';

  /// Үнэлгээ өгч болох төлвүүд (backend: OrderController::REVIEWABLE).
  static const reviewable = {completed, 'delivered'};
  static const disputed = 'disputed';
  static const cancelled = 'cancelled';

  static const transfer = {
    paidByUser,
    confirmedPaid,
    shipped,
    completed,
    disputed,
  };

  /// Явцын алхам (1–4). disputed нь дэлгүүрийн баталгаажуулалт хүлээж буй алхам дээр үлдэнэ.
  static int step(String status) => switch (status) {
    paidByUser || disputed => 2,
    // Хүргэлтэнд гарсан ч барааг хүлээж авах алхам хэвээр байна.
    confirmedPaid || shipped => 3,
    completed => 4,
    _ => 1,
  };

  /// Хэрэглэгчид харагдах төлвийн нэр.
  static String label(String status) => switch (status) {
    pending => 'Төлбөр шилжүүлэх',
    paidByUser => 'Дэлгүүр төлбөр шалгаж байна',
    confirmedPaid => 'Төлбөр баталгаажсан',
    shipped => 'Хүргэлтэнд гарсан',
    completed => 'Дууссан',
    disputed => 'Маргаантай',
    cancelled => 'Цуцлагдсан',
    _ => status,
  };
}
