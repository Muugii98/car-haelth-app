import 'package:lambda/modules/network_util.dart';
import 'package:car_health/app.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  Get.put(NetworkUtil()).initNetwork(baseUrl);
  Get.put(AppController());
  runApp(const MyApp());
}
