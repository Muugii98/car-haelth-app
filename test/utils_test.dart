import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('json', () {
    test('toInt: num, string, буруу утга', () {
      expect(toInt(5), 5);
      expect(toInt(5.9), 5);
      expect(toInt('12'), 12);
      expect(toInt('abc'), 0);
      expect(toInt(null, 7), 7);
      expect(toInt('85000.00'), 85000);
      expect(toIntOrNull(''), isNull);
      expect(toDouble('47.91'), 47.91);
      expect(toDoubleOrNull(null), isNull);
      expect(toBool(1), isTrue);
      expect(toBool('0'), isFalse);
      expect(mapOrNull([]), isNull);
      expect(asList('x'), isEmpty);
    });

    test('jsonMap / jsonList: хүлээгдээгүй төрөлд crash хийхгүй', () {
      expect(jsonMap('x'), isEmpty);
      expect(jsonMap({'a': 1}), {'a': 1});
      expect(jsonList<int>(null, (m) => 1), isEmpty);
      expect(
        jsonList<int>([
          {'v': 1},
          'skip',
          {'v': 2},
        ], (m) => m['v'] as int),
        [1, 2],
      );
    });

    test('apiMsg', () {
      expect(apiMsg({'msg': ' Алдаа '}), 'Алдаа');
      expect(apiMsg({'msg': ''}), isNull);
      expect(apiMsg('x'), isNull);
    });
  });

  group('money', () {
    test('groupDigits / money / parseMoney', () {
      expect(groupDigits(1234567), '1,234,567');
      expect(groupDigits(999), '999');
      expect(money(85000), '₮85,000');
      expect(money(0), '₮—');
      expect(money(0, zero: '0₮'), '0₮');
      expect(parseMoney('85,000₮'), 85000);
      expect(parseMoney(''), 0);
    });

    test('MoneyInputFormatter хэт урт тоонд хуучин утгаа үлдээнэ', () {
      const old = TextEditingValue(text: '1,000');
      final r = MoneyInputFormatter().formatEditUpdate(
        old,
        const TextEditingValue(text: '12345678901234567890123'),
      );
      expect(r.text, '1,000');
    });

    test('MoneyInputFormatter мянгатын таслал тавина', () {
      final r = MoneyInputFormatter().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1234a5'),
      );
      expect(r.text, '12,345');
      expect(r.selection.baseOffset, r.text.length);
    });
  });

  group('time', () {
    test('timeAgo', () {
      final now = DateTime.now();
      expect(timeAgo(null), '');
      expect(timeAgo(now), 'Дөнгөж сая');
      expect(timeAgo(now.subtract(const Duration(minutes: 5))), '5 мин өмнө');
      expect(timeAgo(now.subtract(const Duration(hours: 3))), '3 цагийн өмнө');
      expect(
        timeAgo(now.subtract(const Duration(days: 1, hours: 1))),
        'Өчигдөр',
      );
      expect(timeAgo(DateTime(2020, 1, 5)), '2020-01-05');
    });

    test('formatShortDateTime', () {
      expect(formatShortDateTime(DateTime(2026, 3, 4, 9, 7)), '03-04 09:07');
    });
  });

  test('Roles.isBusiness', () {
    expect(Roles.isBusiness(Roles.shop), isTrue);
    expect(Roles.isBusiness(Roles.repair), isTrue);
    expect(Roles.isBusiness(Roles.user), isFalse);
    expect(Roles.isBusiness(null), isFalse);
  });
}
