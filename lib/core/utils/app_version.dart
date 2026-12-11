import 'dart:async';

import 'package:car_health/core/utils/dialogs.dart';

import 'dart:io';

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:car_health/core/utils/launch.dart';

/// Хувилбар шалгана (fat-ийн /api/check-version-тэй ижил). Үргэлжлүүлж болох бол true.
/// Заавал шинэчлэх хувилбар бол dialog хаагдахгүй, false буцаахгүй (хэзээ ч).
Future<bool> checkAppVersion() async {
  final Object? res;
  try {
    final info = await PackageInfo.fromPlatform();
    // Офлайн үед алдааны dialog гаргахгүй, апп үргэлжилнэ.
    // Удаан/гацсан сүлжээнд splash дээр хэт удаан зогсохгүй: 8 сек-ээс удвал алгасна.
    res = await Get.find<NetworkUtil>()
        .postNotShowError('/api/check-version', {
          'platform_type': Platform.isAndroid ? 'android' : 'ios',
          'version': '${info.version}+${info.buildNumber}',
        })
        .timeout(const Duration(seconds: 8));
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
        backgroundColor: C.dialog,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black,
        elevation: 24,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26.r),
          side: const BorderSide(color: C.dialogBorder),
        ),
        title: Text('${res['title'] ?? 'Шинэчлэлт хийнэ үү!'}'),
        content: Text('${res['msg'] ?? ''}'),
        actions: [
          if (!required)
            TextButton(
              onPressed: () => popRoute(true),
              child: const Text('Алгасах', style: TextStyle(color: C.muted)),
            ),
          TextButton(
            onPressed: () {
              final uri = Uri.tryParse(link);
              if (link.isNotEmpty && uri != null) unawaited(openExternal(uri));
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
