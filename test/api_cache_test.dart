import 'package:car_health/core/utils/api_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Сүлжээгүйгээр хариуг удирдах хуурамч NetworkUtil.
class _FakeNet extends NetworkUtil {
  NetResult next = const NetResult(200, {'status': true, 'data': []});
  int calls = 0;

  @override
  Future<NetResult> getWithStatus(String url, {dynamic params}) async {
    calls++;
    await Future<void>.delayed(Duration.zero);
    return next;
  }
}

void main() {
  late _FakeNet net;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiCache.clear();
    net = _FakeNet();
  });

  test('зэрэг дуудлагыг нэг хүсэлт болгоно', () async {
    await Future.wait([ApiCache.get(net, '/a'), ApiCache.get(net, '/a')]);
    expect(net.calls, 1);
  });

  test('ttl доторх дуудлага кэшээс', () async {
    await ApiCache.get(net, '/a', ttl: const Duration(minutes: 1));
    await ApiCache.get(net, '/a', ttl: const Duration(minutes: 1));
    expect(net.calls, 1);
    await ApiCache.get(net, '/a', ttl: const Duration(minutes: 1), force: true);
    expect(net.calls, 2);
  });

  test('сүлжээ тасрахад сүүлийн амжилттай хариу', () async {
    final ok = {
      'status': true,
      'data': [1],
    };
    net.next = NetResult(200, ok);
    await ApiCache.get(net, '/a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    net.next = const NetResult(null, null);
    expect(await ApiCache.get(net, '/a'), ok);
  });

  test('4xx үед кэш рүү унахгүй', () async {
    net.next = const NetResult(200, {
      'status': true,
      'data': [1],
    });
    await ApiCache.get(net, '/a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    net.next = const NetResult(401, {'status': false});
    expect(await ApiCache.get(net, '/a'), {'status': false});
  });

  test('clear-ийн дараа хуучин кэш буцахгүй', () async {
    net.next = const NetResult(200, {
      'status': true,
      'data': [1],
    });
    await ApiCache.get(net, '/a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await ApiCache.clear();
    net.next = const NetResult(null, null);
    expect(await ApiCache.get(net, '/a'), isNull);
  });
}
