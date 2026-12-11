import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:car_health/core/utils/push_service.dart';
import 'package:car_health/app.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/material.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Дизайн зөвхөн босоо: утсан дээр хэвтээ эргэхгүй (iPad multitasking үед
  // систем үүнийг үл тооно).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Release build-д debugPrint ч logcat руу гардаг: хэрэглэгчийн мэдээлэл
  // алдагдахгүйн тулд бүрэн унтраана.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  // Утасны мэдэгдэл (Firebase Cloud Messaging). Тохируулаагүй бол чимээгүй алгасагдана.
  await PushService.init();
  Get.put(NetworkUtil(baseUrl: baseUrl));
  Get.put(AppController());
  Get.put(CarService(), permanent: true);
  runApp(const MyApp());
}
