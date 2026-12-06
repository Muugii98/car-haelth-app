import 'dart:async';

import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/controllers/notifications_ctrl.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Хариуг тестээс гараар (Completer-ээр) өгдөг хуурамч NetworkUtil.
class _ManualNet extends NetworkUtil {
  final gets = <Completer<NetResult>>[];
  final posts = <String, Completer<dynamic>>{};

  @override
  Future<NetResult> getWithStatus(String url, {Map<String, dynamic>? params}) {
    final c = Completer<NetResult>();
    gets.add(c);
    return c.future;
  }

  @override
  Future<dynamic> postNotShowError(String url, Object? body) {
    final key = '$url ${body is Map ? body['id'] ?? '' : ''}'.trim();
    return (posts[key] = Completer<dynamic>()).future;
  }
}

Map<String, dynamic> _ok(List data) => {'status': true, 'data': data};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _ManualNet net;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiCache.clear();
    net = _ManualNet();
    Get.put<NetworkUtil>(net);
  });

  tearDown(Get.reset);

  group('ApiCache', () {
    test('clear-ийн өмнө эхэлсэн хүсэлтийн хариуг буцаахгүй', () async {
      final f = ApiCache.get(net, '/a');
      await ApiCache.clear();
      net.gets.single.complete(NetResult(200, _ok([1])));
      expect(await f, isNull);
    });

    test('force нь замд яваа хуучин хүсэлтийг ашиглахгүй', () async {
      final old = ApiCache.get(net, '/a');
      final fresh = ApiCache.get(net, '/a', force: true);
      expect(net.gets, hasLength(2));
      net.gets[0].complete(NetResult(200, _ok(['хуучин'])));
      net.gets[1].complete(NetResult(200, _ok(['шинэ'])));
      expect((await old)['data'], ['хуучин']);
      expect((await fresh)['data'], ['шинэ']);
    });
  });

  group('CarService', () {
    test('logout-ийн дараа ирсэн хуучин жагсаалтыг хэрэгжүүлэхгүй', () async {
      final cars = Get.put(CarService());
      final loading = cars.load();
      cars.reset(); // хэрэглэгч гарлаа
      net.gets.single.complete(
        NetResult(
          200,
          _ok([
            {'id': 1, 'name': 'Өмнөх хэрэглэгчийн машин'},
          ]),
        ),
      );
      expect(await loading, isFalse);
      expect(cars.cars, isEmpty);
      expect(cars.loaded, isFalse);
    });

    test('ердийн ачаалал жагсаалтыг хэрэгжүүлнэ', () async {
      final cars = Get.put(CarService());
      final loading = cars.load();
      net.gets.single.complete(
        NetResult(
          200,
          _ok([
            {'id': 1, 'name': 'Prius', 'is_default': 1},
          ]),
        ),
      );
      expect(await loading, isTrue);
      expect(cars.activeCar.name, 'Prius');
    });
  });

  group('NotificationsController', () {
    testWidgets('амжилтгүй уншилт зөвхөн тухайн мэдэгдлийг буцаана', (
      tester,
    ) async {
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      final c = Get.put(NotificationsController());
      net.gets.single.complete(
        NetResult(
          200,
          _ok([
            {'id': 1, 'title': 'A'},
            {'id': 2, 'title': 'B'},
          ]),
        ),
      );
      await tester.pump();
      expect(c.unread, 2);

      final first = c.markRead(c.items[0]);
      final second = c.markRead(c.items[1]);
      expect(c.unread, 0); // шууд харагдана

      net.posts['/api/notification/read 2']!.complete({'status': true});
      net.posts['/api/notification/read 1']!.complete({'status': false});
      await first;
      await second;

      expect(c.items.firstWhere((n) => n.id == 1).read, isFalse);
      expect(c.items.firstWhere((n) => n.id == 2).read, isTrue);

      // Snackbar-ийн timer-ууд дуусах хүртэл.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}
