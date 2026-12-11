import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/utils/json.dart';

/// Захиалгын дэлгэрэнгүй (backend: /api/order/detail, /api/order/create, /paid, /complete).
/// Хэрэглэгч саналыг баталгаажуулсны дараа л дэлгүүрийн нэр, утас, хаяг,
/// банкны данс энд ирнэ.
class OrderDetail with IdEquality {
  @override
  final int id;
  final int amount;
  final String no, status, paymentStatus, title, referenceCode, receiptUrl;
  final String address;
  final DateTime? createdAt, paidAt, confirmedAt, completedAt;

  // ---- Дэлгүүр ----
  final String shop, shopLogo, shopPhone, shopAddress;
  final double? shopLat, shopLng;

  /// Дэлгүүрийн үнэлгээ ба дууссан захиалгын тоо (итгэл төрүүлэх).
  final double shopRating;
  final int shopRatingCount, shopSalesCount;

  /// Хэрэглэгчийн өгсөн үнэлгээ, сэтгэгдэл (өгөөгүй бол null).
  final OrderReview? review;

  // ---- Банкны данс ----
  final String bankName, bankAccount, bankAccountName;

  const OrderDetail({
    required this.id,
    required this.no,
    required this.status,
    required this.amount,
    this.paymentStatus = 'unpaid',
    this.title = '',
    this.referenceCode = '',
    this.receiptUrl = '',
    this.address = '',
    this.createdAt,
    this.paidAt,
    this.confirmedAt,
    this.completedAt,
    this.shop = '',
    this.shopLogo = '',
    this.shopPhone = '',
    this.shopAddress = '',
    this.shopLat,
    this.shopLng,
    this.shopRating = 0,
    this.shopRatingCount = 0,
    this.shopSalesCount = 0,
    this.review,
    this.bankName = '',
    this.bankAccount = '',
    this.bankAccountName = '',
  });

  factory OrderDetail.fromJson(Map j) {
    final shop = jsonMap(j['shop']);
    final bank = jsonMap(j['bank']);
    DateTime? date(dynamic v) =>
        v == null ? null : DateTime.tryParse('$v')?.toLocal();
    String str(dynamic v) => v == null ? '' : '$v'.trim();
    return OrderDetail(
      id: toInt(j['id']),
      no: str(j['no']),
      status: str(j['status']),
      paymentStatus: str(j['payment_status']),
      amount: toInt(j['amount']),
      title: str(j['title']),
      referenceCode: str(j['reference_code']),
      receiptUrl: str(j['receipt_url']),
      address: str(j['address']),
      createdAt: date(j['created_at']),
      paidAt: date(j['paid_at']),
      confirmedAt: date(j['confirmed_at']),
      completedAt: date(j['completed_at']),
      shop: str(shop['name']),
      shopLogo: str(shop['logo']),
      shopPhone: str(shop['phone']),
      shopAddress: str(shop['address']),
      shopLat: toDoubleOrNull(shop['lat']),
      shopLng: toDoubleOrNull(shop['lng']),
      shopRating: toDouble(shop['rating']),
      shopRatingCount: toInt(shop['rating_count']),
      shopSalesCount: toInt(shop['sales_count']),
      review: OrderReview.fromJson(j['review']),
      bankName: str(bank['name']),
      bankAccount: str(bank['account']),
      bankAccountName: str(bank['account_name']),
    );
  }

  /// Backend-ийн {status, data:{...}} хариунаас. Алдаатай бол null.
  static OrderDetail? from(dynamic res) =>
      res is Map && res['status'] == true && res['data'] is Map
      ? OrderDetail.fromJson(res['data'] as Map)
      : null;

  String get statusLabel => OrderStatus.label(status);

  int get step => OrderStatus.step(status);

  /// Хэрэглэгч "Төлбөр хийлээ" дарах боломжтой.
  bool get canMarkPaid => status == OrderStatus.pending;

  /// Гүйлгээний зургийг нэмэх/солих боломжтой (дэлгүүр баталгаажуулахаас өмнө).
  bool get canUpdateReceipt => const {
    OrderStatus.pending,
    OrderStatus.paidByUser,
    OrderStatus.disputed,
  }.contains(status);

  /// Хэрэглэгч "Бараагаа авлаа" дарах боломжтой.
  /// Очиж авах: төлбөр баталгаажсан; хүргэлттэй: хүргэлтэнд гарсан.
  bool get canComplete =>
      status == OrderStatus.confirmedPaid || status == OrderStatus.shipped;

  /// Бараагаа хүлээн авсан, үнэлгээ өгөөгүй.
  bool get canReview =>
      OrderStatus.reviewable.contains(status) && review == null;
}

/// Захиалгын үнэлгээ: 1–5 од, заавал биш сэтгэгдэл (/api/order/review).
class OrderReview {
  final int rating;
  final String comment;
  final DateTime? createdAt;
  const OrderReview({required this.rating, this.comment = '', this.createdAt});

  static OrderReview? fromJson(Object? v) {
    final j = mapOrNull(v);
    if (j == null) return null;
    final rating = toInt(j['rating']);
    if (rating < 1) return null;
    return OrderReview(
      rating: rating.clamp(1, 5),
      comment: '${j['comment'] ?? ''}'.trim(),
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    );
  }
}
