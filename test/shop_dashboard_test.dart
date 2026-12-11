import 'dart:async';

import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Хариу хэзээ ч ирэхгүй (гацсан сүлжээ) NetworkUtil.
class _HangingNet extends NetworkUtil {
  @override
  Future<NetResult> getWithStatus(String url, {dynamic params}) =>
      Completer<NetResult>().future;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiCache.clear();
    Get.reset();
    Get.put<NetworkUtil>(_HangingNet());
  });

  // testWidgets нь хуурамч цагтай: pump(хугацаа)-аар timeout-ыг шууд шалгана.
  testWidgets(
    'сүлжээ гацвал 15 сек-ийн дараа skeleton-оос гарч алдаа харуулна',
    (tester) async {
      final c = ShopDashboardController();
      unawaited(c.load());
      await tester.pump(const Duration(seconds: 14));
      expect(c.loading, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(c.loading, isFalse);
      expect(c.failed, isTrue);
    },
  );
}
