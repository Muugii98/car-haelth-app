import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/models/order/payment_flow.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/time_ago.dart';

/// Дэлгүүрт ирсэн захиалга (backend: /api/shop/orders).
class ShopOrder with IdEquality {
  @override
  final int id;
  final int amount;
  final String no, status, title, car, customer, phone, address;

  /// Шилжүүлгийн гүйлгээний утга (CH-xxxxx) ба хэрэглэгчийн хавсаргасан баримт.
  final String referenceCode;
  final String? receiptUrl;
  final DateTime? paidAt;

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
    this.referenceCode = '',
    this.receiptUrl,
    this.paidAt,
    this.createdAt,
  });

  factory ShopOrder.fromJson(Map j) => ShopOrder(
    id: toInt(j['id']),
    no: '${j['no'] ?? ''}',
    status: '${j['status'] ?? 'paid'}',
    amount: toInt(j['amount']),
    title: '${j['title'] ?? 'Сэлбэгийн захиалга'}',
    car: '${j['car'] ?? ''}',
    customer: '${j['customer'] ?? 'Хэрэглэгч'}',
    phone: '${j['phone'] ?? ''}',
    address: '${j['address'] ?? ''}',
    delivery: toBool(j['delivery']),
    referenceCode: '${j['reference_code'] ?? ''}',
    receiptUrl: _nonEmpty(j['receipt_url']),
    paidAt: DateTime.tryParse('${j['paid_at'] ?? ''}')?.toLocal(),
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );

  static String? _nonEmpty(Object? v) {
    final s = '${v ?? ''}'.trim();
    return s.isEmpty ? null : s;
  }

  /// Backend-ийн {status, data:[...]} хариунаас жагсаалт. Алдаатай бол null.
  static List<ShopOrder>? listFrom(dynamic res) =>
      res is Map && res['status'] == true
      ? jsonList(res['data'], ShopOrder.fromJson)
      : null;

  String get age => timeAgo(createdAt);

  /// Дэлгүүрийн данс руу шууд шилжүүлгийн урсгал (хуучин: paid → shipped → delivered).
  bool get isTransfer =>
      referenceCode.isNotEmpty || OrderStatus.transfer.contains(status);

  bool get isDone =>
      status == 'delivered' ||
      status == OrderStatus.completed ||
      status == 'cancelled';

  /// Хэрэглэгч "Төлбөр хийлээ" дарсан: дэлгүүр дансаа шалгаж баталгаажуулна.
  /// disputed (48 цаг хариу өгөөгүй) үед ч баталгаажуулж болно.
  bool get canConfirmPaid =>
      status == OrderStatus.paidByUser || status == OrderStatus.disputed;

  /// Дэлгүүрийн анхаарал шаардсан захиалга (карт тодруулна).
  bool get needsAction => status == 'paid' || canConfirmPaid;

  String get statusLabel => PaymentFlow.shopStatusLabel(
    status,
    transfer: isTransfer,
    delivery: delivery,
  );

  /// Дараагийн төлөвт шилжүүлэх (backend-д илгээх) утга, байхгүй бол null.
  String? get nextStatus {
    // Шинэ урсгал: зөвхөн хүргэлттэй захиалгыг төлбөр баталгаажсаны дараа
    // хүргэлтэнд гаргана. Очиж авах бол юу ч хийхгүй.
    if (isTransfer) {
      return status == OrderStatus.confirmedPaid && delivery ? 'shipped' : null;
    }
    return switch (status) {
      'paid' => 'shipped',
      'shipped' => 'delivered',
      _ => null,
    };
  }

  /// Дараагийн төлөвт шилжүүлэх товчны текст.
  String? get nextLabel {
    if (isTransfer) {
      return status == OrderStatus.confirmedPaid && delivery
          ? 'Хүргэлтэнд гаргах'
          : null;
    }
    return switch (status) {
      'paid' => delivery ? 'Хүргэлтэнд гаргах' : 'Бэлэн болсон',
      'shipped' => delivery ? 'Хүргэж өгсөн' : 'Хүлээлгэж өгсөн',
      _ => null,
    };
  }
}
