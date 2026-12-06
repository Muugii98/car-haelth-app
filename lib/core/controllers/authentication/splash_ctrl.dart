import 'dart:async';

import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/utils/app_version.dart';
import 'package:car_health/core/utils/onboarding_store.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    _start();
  }

  Future<void> _start() async {
    try {
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!await checkAppVersion()) return;
      final results = await Future.wait([
        appController.restoreSession(),
        Future.delayed(const Duration(milliseconds: 600)),
      ]);
      final home = results[0] as String?;
      if (home == null && !await Onboarding.seen()) {
        unawaited(Get.offAllNamed('/onboarding'));
        return;
      }
      unawaited(Get.offAllNamed(home ?? '/login'));
    } catch (e) {
      // Ямар нэг алдаа splash дээр гацаахгүй: нэвтрэх дэлгэц рүү.
      debugPrint('splash алдаа: $e');
      unawaited(Get.offAllNamed('/login'));
    }
  }
}
