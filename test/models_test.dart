import 'package:car_health/core/models/car/car_catalog_model.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/models/notification_model.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/models/request/my_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Car', () {
    test('fromJson: string id, is_default=1', () {
      final c = Car.fromJson({
        'id': '7',
        'name': 'Toyota Prius 20',
        'year': 2009,
        'frame': 'NHW20',
        'engine': '1NZ-FXE',
        'generation_id': 3,
        'is_default': 1,
      });
      expect(c.id, 7);
      expect(c.year, '2009');
      expect(c.generationId, 3);
      expect(c.isDefault, isTrue);
      expect(c.short, 'Toyota Prius 20 · NHW20');
    });

    test('toJson: generation_id 0 бол илгээхгүй', () {
      expect(
        const Car('A', '2010', '', '').toJson(),
        isNot(contains('generation_id')),
      );
      expect(
        const Car(
          'A',
          '2010',
          '',
          '',
          generationId: 4,
        ).toJson()['generation_id'],
        4,
      );
    });

    test('listFrom: status=false эсвэл буруу хариу → null', () {
      expect(Car.listFrom({'status': false}), isNull);
      expect(Car.listFrom('error'), isNull);
      expect(
        Car.listFrom({
          'status': true,
          'data': [
            {'id': 1, 'name': 'A'},
            'junk',
          ],
        })!.length,
        1,
      );
    });
  });

  test('IdEquality: ижил төрөл + id тэнцүү', () {
    expect(
      const Car('A', '', '', '', id: 1),
      const Car('B', '', '', '', id: 1),
    );
    expect(
      const Car('A', '', '', '', id: 1),
      isNot(const Car('A', '', '', '', id: 2)),
    );
    expect(
      {const MyRequest('x', 0, id: 1), const MyRequest('y', 2, id: 1)}.length,
      1,
    );
  });

  test('Offer.fromJson: дэлгүүрийн мэдээлэл, condition орчуулга', () {
    final o = Offer.fromJson({
      'id': 5,
      'price': 85000,
      'condition': 'used',
      'warranty': '3 сар',
      'images': ['/uploads/a.jpg'],
      'shop': {
        'id': 2,
        'name': 'Дэлгүүр',
        'rating': 4.5,
        'rating_count': 10,
        'lat': 47.9,
        'lng': 106.9,
        'address': 'БЗД',
      },
    });
    expect(o.id, 5);
    expect(o.shop, 'Дэлгүүр');
    expect(o.condition, 'Хуучин');
    expect(o.district, 'БЗД');
    expect(o.lat, 47.9);
    expect(o.images, ['/uploads/a.jpg']);
    expect(Offer.fromJson({}).shop, '');
  });

  test('MyRequest.fromJson', () {
    final r = MyRequest.fromJson({
      'id': 9,
      'title': 'Толь',
      'offers_count': 3,
      'status': 'accepted',
    });
    expect(r.offers, 3);
    expect(r.status, 'accepted');
    expect(MyRequest.fromJson({}).status, 'open');
  });

  test('AppNotification: copyWith(read) бусдыг хадгална', () {
    final n = AppNotification.fromJson({
      'id': 1,
      'title': 'T',
      'type': 'offer',
    });
    final r = n.copyWith(read: true);
    expect(n.read, isFalse);
    expect(r.read, isTrue);
    expect(r.title, 'T');
    expect(r.icon, n.icon);
    expect(r, n);
  });

  test('Серверийн string тоо, PHP хоосон объект ([]) crash хийхгүй', () {
    final o = Offer.fromJson({
      'id': '5',
      'price': '85000.00',
      'shop': {'rating': '4.5', 'lat': '47.91', 'lng': '106.9'},
      'images': null,
    });
    expect(o.id, 5);
    expect(o.price, 85000);
    expect(o.rating, 4.5);
    expect(o.lat, 47.91);
    expect(o.images, isEmpty);
    expect(Offer.fromJson({'shop': []}).shop, '');
    expect(MyRequest.fromJson({'offers_count': '3'}).offers, 3);
    expect(AppNotification.fromJson({'id': 1, 'read': 1}).read, isTrue);
  });

  test('шинэ хүсэлтийн мэдэгдлийг саналынхаас ялгана', () {
    // Дэлгүүрт: шинэ хүсэлт (type=request) → самбарын "Ирсэн" таб руу.
    final fresh = AppNotification.fromJson({
      'id': 9,
      'type': 'request',
      'ref_type': 'request',
      'ref_id': 12,
      'title': 'Шинэ хүсэлт',
      'read': 0,
    });
    expect(fresh.isNewRequest, isTrue);
    // Хэрэглэгчид: "Шинэ санал ирлээ" (type=offer, ref_type=request) — хүсэлт биш.
    final offer = AppNotification.fromJson({
      'id': 10,
      'type': 'offer',
      'ref_type': 'request',
      'ref_id': 12,
    });
    expect(offer.isNewRequest, isFalse);
  });

  test('year_end хоосон үе одоо хүртэл гэж уншигдана', () {
    final g = CarGeneration.fromJson({'year_start': 2015, 'year_end': null});
    expect(g.ongoing, isTrue);
    expect(g.end, DateTime.now().year);
    expect(g.years, '2015–одоо');

    final closed = CarGeneration.fromJson({
      'year_start': '2009',
      'year_end': '2015',
    });
    expect(closed.ongoing, isFalse);
    expect(closed.years, '2009–2015');
  });
}
