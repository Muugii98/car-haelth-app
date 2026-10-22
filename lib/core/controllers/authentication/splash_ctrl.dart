import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/utils/app_version.dart';
import 'package:car_health/ui/views/onboarding_page.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    _start();
  }

  Future<void> _start() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!await checkAppVersion()) return;
    final results = await Future.wait([
      appController.restoreSession(),
      Future.delayed(const Duration(milliseconds: 600)),
    ]);
    final home = results[0] as String?;
    if (home == null && !await Onboarding.seen()) {
      Get.offAllNamed('/onboarding');
      return;
    }
    Get.offAllNamed(home ?? '/login');
  }
}
