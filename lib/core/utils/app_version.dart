import 'dart:io';

import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Хувилбар шалгана (fat-ийн /api/check-version-тэй ижил). Үргэлжлүүлж болох бол true.
/// Заавал шинэчлэх хувилбар бол dialog хаагдахгүй, false буцаахгүй (хэзээ ч).
Future<bool> checkAppVersion() async {
  final info = await PackageInfo.fromPlatform();
  final res = await Get.find<NetworkUtil>().post('/api/check-version', {
    'platform_type': Platform.isAndroid ? 'android' : 'ios',
    'version': '${info.version}+${info.buildNumber}',
  });
  if (res is! Map || res['status'] == true) return true;

  final required = res['update'] == 1;
  final link = '${res['link'] ?? ''}';
  final skip = await Get.dialog<bool>(
    PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text('${res['title'] ?? 'Шинэчлэлт хийнэ үү!'}'),
        content: Text('${res['msg'] ?? ''}'),
        actions: [
          if (!required)
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Алгасах', style: TextStyle(color: C.muted)),
            ),
          TextButton(
            onPressed: () {
              if (link.isNotEmpty) {
                launchUrl(
                  Uri.parse(link),
                  mode: LaunchMode.externalApplication,
                );
              }
            },
            child: const Text('Шинэчлэх', style: TextStyle(color: C.orange)),
          ),
        ],
      ),
    ),
    barrierDismissible: false,
  );
  return skip == true;
}
