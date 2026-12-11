import 'package:car_health/core/models/notification_model.dart';
import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/models/order/payment_flow.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/models/shop/bank_request_model.dart';
import 'package:car_health/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

/// Шууд шилжүүлгийн урсгалын дэлгүүр талын логик (5-р алхам).
void main() {
  ShopOrder order(
    String status, {
    String ref = 'CH-12345',
    bool delivery = false,
  }) => ShopOrder.fromJson({
    'id': 4,
    'status': status,
    'reference_code': ref,
    'receipt_url': '',
    'amount': 45000,
    'delivery': delivery,
  });

  group('ShopOrder', () {
    test('шилжүүлгийн төлөв, "Хүлээн авлаа" зөвхөн paid_by_user/disputed', () {
      expect(order('pending').isTransfer, isTrue);
      expect(order('pending').canConfirmPaid, isFalse);
      expect(order('paid_by_user').canConfirmPaid, isTrue);
      expect(order('disputed').canConfirmPaid, isTrue);
      expect(order('confirmed_paid').canConfirmPaid, isFalse);
      expect(order('paid_by_user').statusLabel, 'Төлбөр шалгах');
      expect(order('completed').isDone, isTrue);
      // Шилжүүлгийн захиалгад хуучин "Бэлтгэх → Хүргэлт" товч гарахгүй.
      expect(order('confirmed_paid').nextLabel, isNull);
    });

    test('хоосон receipt_url → null', () {
      expect(order('paid_by_user').receiptUrl, isNull);
    });

    test(
      'төлбөр баталгаажсаны дараа зөвхөн хүргэлттэйг хүргэлтэнд гаргана',
      () {
        final delivery = order('confirmed_paid', delivery: true);
        expect(delivery.nextStatus, 'shipped');
        expect(delivery.nextLabel, 'Хүргэлтэнд гаргах');
        expect(delivery.statusLabel, 'Бараа хүлээлгэн өгөх');
        // Очиж авах захиалгад дэлгүүрээс нэмэлт үйлдэл байхгүй.
        expect(order('confirmed_paid').nextStatus, isNull);
        // Хүргэлтэнд гарсны дараа дэлгүүр дахин товчтой болохгүй.
        final shipped = order('shipped', delivery: true);
        expect(shipped.nextStatus, isNull);
        expect(shipped.nextLabel, isNull);
        expect(shipped.statusLabel, 'Хүргэлтэнд гарсан');
        expect(shipped.isDone, isFalse);
      },
    );

    test('хуучин урсгал өөрчлөгдөөгүй', () {
      final o = order('paid', ref: '');
      expect(o.isTransfer, isFalse);
      expect(o.statusLabel, 'Бэлтгэх');
      expect(o.nextStatus, 'shipped');
      expect(o.needsAction, isTrue);
    });
  });

  group('PaymentFlow', () {
    test('алхмын шошго нэг эх сурвалжаас ирнэ', () {
      expect(PaymentFlow.steps.length, 4);
      expect(PaymentFlow.stepsFor(transfer: true), PaymentFlow.steps);
      expect(PaymentFlow.stepsFor(transfer: false), PaymentFlow.legacySteps);
      expect(PaymentFlow.currentLabel(OrderStatus.pending), 'Төлбөр шилжүүлэх');
      expect(
        PaymentFlow.currentLabel(OrderStatus.confirmedPaid),
        'Бараагаа авах',
      );
      expect(PaymentFlow.currentLabel(OrderStatus.disputed), 'Маргаан шалгах');
      expect(
        PaymentFlow.currentLabel(OrderStatus.shipped),
        'Хүргэлтэнд гарсан',
      );
    });

    test('дэлгүүрийн төлөв/алдааны тайлбар', () {
      expect(
        PaymentFlow.shopStatusLabel(
          OrderStatus.paidByUser,
          transfer: true,
          delivery: true,
        ),
        'Төлбөр шалгах',
      );
      expect(
        PaymentFlow.shopStatusLabel('paid', transfer: false, delivery: true),
        'Бэлтгэх',
      );
      expect(
        PaymentFlow.shopHint(OrderStatus.paidByUser),
        contains('"Хүлээн авлаа"'),
      );
      expect(
        PaymentFlow.shopHint(OrderStatus.confirmedPaid),
        contains('хүлээлгэн өгнө'),
      );
      expect(
        PaymentFlow.shopStatusLabel(
          OrderStatus.shipped,
          transfer: true,
          delivery: true,
        ),
        'Хүргэлтэнд гарсан',
      );
    });

    test('хэрэглэгчийн төлбөрийн товч', () {
      expect(
        PaymentFlow.userActionLabel(OrderStatus.pending),
        'Төлбөр шилжүүлэх',
      );
      expect(
        PaymentFlow.userActionLabel(OrderStatus.confirmedPaid),
        'Бараагаа авлаа',
      );
      expect(
        PaymentFlow.userActionLabel(OrderStatus.paidByUser),
        'Төлбөрийн мэдээлэл',
      );
    });
  });

  group('банкны талбар', () {
    test('данс солих хүсэлтэд гурвуулаа заавал', () {
      expect(validateRequired('', 'Банкны нэрээ'), isNotNull);
      expect(validateRequired('  ', 'Банкны нэрээ'), isNotNull);
      expect(validateRequired('Хаан банк', 'Банкны нэрээ'), isNull);
      expect(validateBankAccount(''), isNotNull);
    });

    test('дансны дугаар backend-ийн regex-тэй ижил', () {
      expect(validateBankAccount('5000123456'), isNull);
      expect(validateBankAccount('MN12 0005 00'), isNull);
      expect(validateBankAccount('12'), isNotNull);
      expect(validateBankAccount('50-001'), isNotNull);
    });
  });

  test('мэдэгдэл: ref_type=order бол захиалга руу шилжинэ', () {
    final n = AppNotification.fromJson({
      'id': 1,
      'type': 'payment',
      'ref_type': 'order',
      'ref_id': 4,
    });
    expect(n.isOrder, isTrue);
    expect(n.copyWith(read: true).isOrder, isTrue);
    expect(AppNotification.fromJson({'id': 2}).isOrder, isFalse);
  });

  group('данс солих хүсэлт', () {
    test('хүсэлт байхгүй бол null', () {
      expect(BankRequest.fromJson(null), isNull);
    });

    test('татгалзсан хүсэлт шалтгаантай уншигдана', () {
      final r = BankRequest.fromJson({
        'id': 3,
        'bank_name': 'Хаан банк',
        'bank_account': '5000123456',
        'bank_account_name': 'Тест',
        'status': 'rejected',
        'admin_note': 'Данс эзэмшигч таарахгүй',
        'created_at': '2026-12-07 20:00:00',
      })!;
      expect(r.isRejected, isTrue);
      expect(r.isPending, isFalse);
      expect(r.bankText, 'Хаан банк · 5000123456 · Тест');
      expect(r.adminNote, 'Данс эзэмшигч таарахгүй');
      expect(r.createdAt, isNotNull);
    });

    test('мэдэгдэл: ref_type=bank_request', () {
      final n = AppNotification.fromJson({
        'id': 5,
        'ref_type': 'bank_request',
        'ref_id': 3,
      });
      expect(n.isBankRequest, isTrue);
      expect(n.isOrder, isFalse);
    });
  });

  test('захиалгын дэлгэрэнгүй: дэлгүүрийн үнэлгээ, борлуулалт', () {
    final o = OrderDetail.fromJson({
      'id': 6,
      'status': 'pending',
      'shop': {
        'name': 'akuma',
        'rating': 4.5,
        'rating_count': 8,
        'sales_count': 12,
      },
    });
    expect(o.shopRating, 4.5);
    expect(o.shopRatingCount, 8);
    expect(o.shopSalesCount, 12);
    // Хуучин backend (талбаргүй) → 0
    final old = OrderDetail.fromJson({
      'id': 6,
      'status': 'pending',
      'shop': {},
    });
    expect(old.shopRating, 0);
    expect(old.shopSalesCount, 0);
  });

  test('хүргэлтэнд гарсан захиалгыг хэрэглэгч хүлээн авч дуусгана', () {
    OrderDetail order(String status) =>
        OrderDetail.fromJson({'id': 4, 'status': status});
    expect(order('confirmed_paid').canComplete, isTrue);
    expect(order('shipped').canComplete, isTrue);
    expect(order('paid_by_user').canComplete, isFalse);
    expect(OrderStatus.step('shipped'), OrderStatus.step('confirmed_paid'));
    expect(
      PaymentFlow.userHint(order('shipped')),
      contains('хүргэлтэнд гаргалаа'),
    );
  });

  test('баримтыг зөвхөн төлбөр баталгаажахаас өмнө сольж болно', () {
    OrderDetail order(String status) =>
        OrderDetail.fromJson({'id': 4, 'status': status});
    expect(order('pending').canUpdateReceipt, isTrue);
    expect(order('paid_by_user').canUpdateReceipt, isTrue);
    expect(order('disputed').canUpdateReceipt, isTrue);
    expect(order('confirmed_paid').canUpdateReceipt, isFalse);
    expect(order('completed').canUpdateReceipt, isFalse);
  });

  group('үнэлгээ', () {
    test('дууссан, үнэлгээгүй захиалгад үнэлгээ өгч болно', () {
      final done = Order.fromJson({'id': 4, 'status': 'completed'});
      expect(done.canReview, isTrue);
      final legacy = Order.fromJson({'id': 1, 'status': 'delivered'});
      expect(legacy.canReview, isTrue);
      final reviewed = Order.fromJson({
        'id': 4,
        'status': 'completed',
        'review_rating': 5,
      });
      expect(reviewed.canReview, isFalse);
      expect(reviewed.reviewRating, 5);
      final active = Order.fromJson({'id': 6, 'status': 'confirmed_paid'});
      expect(active.canReview, isFalse);
    });

    test('дэлгэрэнгүй: review уншигдана', () {
      final o = OrderDetail.fromJson({
        'id': 4,
        'status': 'completed',
        'review': {'rating': 4, 'comment': ' Сайн '},
      });
      expect(o.canReview, isFalse);
      expect(o.review!.rating, 4);
      expect(o.review!.comment, 'Сайн');
      final none = OrderDetail.fromJson({'id': 4, 'status': 'completed'});
      expect(none.review, isNull);
      expect(none.canReview, isTrue);
    });
  });
}
