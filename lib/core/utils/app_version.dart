import 'dart:io';

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Хувилбар шалгана (fat-ийн /api/check-version-тэй ижил). Үргэлжлүүлж болох бол true.
/// Заавал шинэчлэх хувилбар бол dialog хаагдахгүй, false буцаахгүй (хэзээ ч).
Future<bool> checkAppVersion() async {
  final Object? res;
  try {
    final info = await PackageInfo.fromPlatform();
    // Офлайн үед алдааны dialog гаргахгүй, апп үргэлжилнэ.
    res = await Get.find<NetworkUtil>().postNotShowError('/api/check-version', {
      'platform_type': Platform.isAndroid ? 'android' : 'ios',
      'version': '${info.version}+${info.buildNumber}',
    });
  } catch (_) {
    return true;
  }
  // Зөвхөн сервер шинэчлэлт гэж тодорхой хэлсэн үед (status:false + update)
  // dialog гаргана. 5xx/404 зэрэг өөр хариу (`{"message": ...}`) апп-ыг саатуулахгүй.
  if (res is! Map || res['status'] != false || !res.containsKey('update')) {
    return true;
  }

  final required = toBool(res['update']);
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
