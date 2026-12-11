import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/utils/money.dart';

/// Шууд шилжүүлгийн захиалгын урсгалын нэгдсэн текст, алхмын metadata.
///
/// Өмнө нь ижил төлөв → текст/алхам/товчны логик `order_transfer_page`,
/// `active_order_card`, `shop_order_transfer_info`, `shop_order_model` гэсэн
/// 4 газар давхардаж байсан. Одоо бүгд энэ классыг ашиглана — шинэ төлөв
/// нэмэхэд зөвхөн энд нэмнэ.
class PaymentFlow {
  PaymentFlow._();

  /// Шилжүүлгийн урсгалын 4 алхам (дэлгүүрийн данс руу шилжүүлэх).
  static const steps = [
    'Захиалга баталгаажсан',
    'Төлбөр шилжүүлэх',
    'Дэлгүүр төлбөр шалгах',
    'Бараа хүлээн авах',
  ];

  /// Хуучин урсгалын 4 алхам (paid → shipped → delivered).
  static const legacySteps = [
    'Төлбөр төлөгдсөн',
    'Дэлгүүр бэлтгэж байна',
    'Хүргэлтэнд гарсан',
    'Хүлээн авсан',
  ];

  static List<String> stepsFor({required bool transfer}) =>
      transfer ? steps : legacySteps;

  /// Одоогийн алхмын үйлдэл (явцын зураасны доор харагдана).
  static String currentLabel(String status) => switch (status) {
    OrderStatus.pending => 'Төлбөр шилжүүлэх',
    OrderStatus.paidByUser => 'Дэлгүүр төлбөр шалгаж байна',
    OrderStatus.confirmedPaid => 'Бараагаа авах',
    OrderStatus.shipped => 'Хүргэлтэнд гарсан',
    OrderStatus.disputed => 'Маргаан шалгах',
    OrderStatus.completed => 'Дууссан',
    OrderStatus.cancelled => 'Цуцлагдсан',
    _ => 'Төлбөр',
  };

  /// Хэрэглэгчид "одоо юу хийх вэ" гэдгийг тайлбарлана.
  static String? userHint(OrderDetail o) => switch (o.status) {
    OrderStatus.pending =>
      'Доорх данс руу ${money(o.amount)} шилжүүлээд гүйлгээний утга дээр '
          '${o.referenceCode}-г бичнэ үү. Дараа нь "Төлбөр хийлээ" дарна.',
    OrderStatus.paidByUser =>
      'Дэлгүүр дансаа шалгаад төлбөрөө баталгаажуулна. '
          'Баталгаажмагц мэдэгдэл очно.',
    OrderStatus.confirmedPaid =>
      'Дэлгүүр төлбөрийг хүлээн авлаа. Бараагаа авсны дараа '
          '"Бараагаа авлаа" дарна уу.',
    OrderStatus.shipped =>
      'Дэлгүүр барааг хүргэлтэнд гаргалаа. Хүлээн авсны дараа '
          '"Бараагаа авлаа" дарж баталгаажуулна уу.',
    OrderStatus.disputed =>
      'Дэлгүүр 48 цагийн дотор төлбөрийг баталгаажуулаагүй байна. '
          'Бид шалгаж тантай холбогдоно.',
    OrderStatus.completed => 'Захиалга амжилттай дууслаа.',
    OrderStatus.cancelled => 'Захиалга цуцлагдсан.',
    _ => null,
  };

  /// Дэлгүүрт "одоо юу хийх вэ" гэдгийг тайлбарлана.
  static String? shopHint(String status) => switch (status) {
    OrderStatus.pending =>
      'Хэрэглэгч төлбөрөө таны данс руу шилжүүлэхийг хүлээж байна.',
    OrderStatus.paidByUser =>
      'Хэрэглэгч төлбөрөө шилжүүлсэн гэж мэдэгдлээ. Дансаа шалгаад '
          '"Хүлээн авлаа" дарна уу.',
    OrderStatus.disputed =>
      '48 цагийн дотор баталгаажуулаагүй тул маргаантай болсон. Дансаа '
          'шалгаад төлбөр орсон бол "Хүлээн авлаа" дарна уу.',
    OrderStatus.confirmedPaid =>
      'Бараагаа хэрэглэгчид хүлээлгэн өгнө үү. Хүргэлттэй бол '
          '"Хүргэлтэнд гаргах" дарж хэрэглэгчид мэдэгдэнэ.',
    OrderStatus.shipped =>
      'Бараа хүргэлтэнд гарсан. Хэрэглэгч хүлээн авснаа баталгаажуулахад '
          'захиалга дуусна.',
    _ => null,
  };

  /// Хэрэглэгчийн үндсэн товчны шошго (төлбөрийн хуудас руу шилжих).
  static String userActionLabel(String status) => switch (status) {
    OrderStatus.pending => 'Төлбөр шилжүүлэх',
    OrderStatus.confirmedPaid => 'Бараагаа авлаа',
    _ => 'Төлбөрийн мэдээлэл',
  };

  /// Дэлгүүрт харагдах төлвийн нэр.
  static String shopStatusLabel(
    String status, {
    required bool transfer,
    required bool delivery,
  }) => transfer
      ? switch (status) {
          OrderStatus.pending => 'Төлбөр хүлээгдэж байна',
          OrderStatus.paidByUser => 'Төлбөр шалгах',
          OrderStatus.confirmedPaid => 'Бараа хүлээлгэн өгөх',
          OrderStatus.shipped => 'Хүргэлтэнд гарсан',
          OrderStatus.completed => 'Дууссан',
          OrderStatus.disputed => 'Маргаантай',
          _ => OrderStatus.label(status),
        }
      : switch (status) {
          'paid' => 'Бэлтгэх',
          'shipped' => delivery ? 'Хүргэлтэнд' : 'Бэлэн болсон',
          'delivered' => 'Дууссан',
          'cancelled' => 'Цуцлагдсан',
          _ => 'Төлбөр хүлээгдэж байна',
        };
}
