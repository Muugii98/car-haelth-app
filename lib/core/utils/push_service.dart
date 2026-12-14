import 'dart:async';

import 'package:car_health/core/utils/network_util.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:car_health/material.dart' show AlertDialog, Text, TextButton;
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Апп арын горимд / хаалттай үед ирсэн мессеж. Системийн мэдэгдлийг Firebase
/// өөрөө харуулна: энд зөвхөн Firebase-ийг бэлдэнэ.
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Утасны мэдэгдэл (Firebase Cloud Messaging).
///
/// - Нэвтэрсний дараа төхөөрөмжийн токеныг `/api/device/token` руу илгээнэ.
/// - Сервер (`App\Support\Push`) захиалга, төлбөр, хүргэлт зэрэг үйл явдал бүрд
///   тухайн хэрэглэгчийн бүх утсанд push илгээнэ.
/// - Firebase тохируулаагүй (google-services.json байхгүй) үед алдааг барьж,
///   апп хэвийн ажиллана.
class PushService {
  /// Апп эхлэхэд нэг удаа: Firebase-ийг бэлдэж, сонсогчдыг холбоно.
  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

      final messaging = FirebaseMessaging.instance;

      // Токен бэлэн болмогц / солигдоход серверт хадгална (firebase_messaging 17).
      messaging.onRegistered.listen((token) {
        _token = token;
        // Тест мэдэгдэл илгээхэд токеныг лог дээрээс хуулж авна.
        debugPrint('FCM токен: $token');
        unawaited(_save(token));
      });

      // Апп нээлттэй үед системийн мэдэгдэл гарахгүй тул snackbar-аар мэдэгдэнэ.
      FirebaseMessaging.onMessage.listen((m) {
        final n = m.notification;
        if (n == null) return;
        Get.snackbar(n.title ?? 'Мэдэгдэл', n.body ?? '');
      });

      // Мэдэгдэл дарж апп нээгдэхэд мэдэгдлийн хуудас руу шилжинэ.
      FirebaseMessaging.onMessageOpenedApp.listen((_) => _openNotifications());
    } catch (e) {
      debugPrint('Push идэвхжсэнгүй: $e');
    }
  }

  /// Апп нээгдэж UI бэлэн болсны дараа дуудна: мэдэгдлийн зөвшөөрөл асууна.
  /// iOS дээр системийн dialog зөвхөн апп идэвхтэй үед гардаг тул
  /// `runApp`-аас өмнө асуувал заримдаа гардаггүй.
  static Future<void> requestPermission() async {
    if (kIsWeb) return;
    try {
      final messaging = FirebaseMessaging.instance;
      var status = (await messaging.getNotificationSettings()).authorizationStatus;
      // Зөвшөөрөл эсвэл татгалзал аль хэдийн сонгогдсон бол iOS дахин асуухгүй.
      if (status == AuthorizationStatus.notDetermined) {
        status = (await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        )).authorizationStatus;
      }
      debugPrint('Мэдэгдлийн зөвшөөрөл: ${status.name}');
      if (status == AuthorizationStatus.denied) {
        _showDeniedDialog();
        return;
      }
      // iOS: зөвшөөрөл олгогдсоны дараа алсын мэдэгдлийн бүртгэлийг идэвхжүүлнэ.
      // Үүнгүйгээр APNs токен гарч ирж, FCM токен (FID) үүсэхгүй.
      // Firebase-ийн шинэ `register()` нь iOS дээр `invalid-request` буцаадаг
      // тул ашиглахгүй: токеныг `getToken()`-оор шууд авна (доор).
      // iOS: апп нээлттэй үед ч системийн мэдэгдэл харуулна.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      // `onRegistered` (FID) ирэхийг хүлээхгүй: FCM токеныг шууд авахыг оролдоно.
      unawaited(fetchToken());
    } catch (e) {
      debugPrint('Мэдэгдлийн зөвшөөрөл асууж чадсангүй: $e');
    }
  }

  /// Нэвтэрсний дараа дуудна: зөвшөөрлийг асууж, токеныг серверт хадгална.
  /// (Апп эхлэхэд нэвтрээгүй тул сервер 401 буцаадаг — зөвшөөрлийг нэвтрэхээс
  /// өмнө асуух шаардлагагүй.)
  static Future<void> onLoggedIn() async {
    await requestPermission();
  }

  /// FCM токеныг хэд хэдэн удаа оролдож, серверт хадгална.
  /// Android дээр токен шууд ирдэг; iOS дээр APNs токен бэлэн болтол хүлээнэ.
  static Future<void> fetchToken() async {
    if (kIsWeb) return;
    for (var i = 0; i < 6; i++) {
      try {
        final messaging = FirebaseMessaging.instance;
        final apns = defaultTargetPlatform == TargetPlatform.iOS
            ? await messaging.getAPNSToken()
            : null;
        // ignore: deprecated_member_use
        final token = await messaging.getToken();
        debugPrint('APNs токен: $apns');
        debugPrint('FCM токен: $token');
        if (token != null && token.isNotEmpty) {
          _token = token;
          await _save(token);
          return;
        }
      } catch (e) {
        debugPrint('Push токен авч чадсангүй: $e');
        return;
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  /// Татгалзсан үед: төхөөрөмжийн тохиргоо руу чиглүүлнэ (iOS дахин асуухгүй).
  static void _showDeniedDialog() {
    if (Get.isDialogOpen ?? false) return;
    Get.dialog(
      AlertDialog(
        title: const Text('Мэдэгдэл хаалттай'),
        content: const Text(
          'Мэдэгдлийн зөвшөөрөл татгалзсан байна. Утасны тохиргооноос '
          'Авто Сэлбэг → Мэдэгдлийг зөвшөөрнө үү.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Хаах'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              unawaited(_openSettings());
            },
            child: const Text('Тохиргоо'),
          ),
        ],
      ),
    );
  }

  static Future<void> _openSettings() async {
    const url = 'app-settings:';
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      debugPrint('Тохиргоо нээж чадсангүй: $e');
    }
  }

  /// Хамгийн сүүлд авсан токен (гарах үед хаахад хэрэглэнэ).
  static String? _token;

  /// Нэвтэрсний дараа дуудна: Firebase-д бүртгүүлж, токеныг сервертэй холбоно.
  /// Токен `onRegistered`-оор ирж, `_save`-аар серверт бичигдэнэ.
  static Future<void> register() async {
    if (kIsWeb) return;
    try {
      // Апп эхлэхэд токен нэвтрэлтгүй ирдэг тул сервер 401 буцаана.
      // Нэвтэрсний дараа ирсэн токеныг дахин илгээнэ.
      final cached = _token;
      if (cached != null && cached.isNotEmpty) await _save(cached);
      // Токен одоо ч байхгүй бол дахин авахыг оролдоно.
      if (_token == null) unawaited(fetchToken());
    } catch (e) {
      debugPrint('Push токен авч чадсангүй: $e');
    }
  }

  /// Гарах үед дуудна: энэ утас руу мэдэгдэл явуулахгүй.
  static Future<void> unregister() async {
    if (kIsWeb) return;
    final token = _token;
    _token = null;
    try {
      if (token != null && token.isNotEmpty) {
        final http = Get.find<NetworkUtil>();
        await http.dio.post('/api/device/token/delete', data: {'token': token});
      }
      await FirebaseMessaging.instance.unregister();
    } catch (e) {
      debugPrint('Push токен хааж чадсангүй: $e');
    }
  }

  static Future<void> _save(String token) async {
    try {
      final http = Get.find<NetworkUtil>();
      final res = await http.dio.post(
        '/api/device/token',
        data: {
          'token': token,
          'platform': defaultTargetPlatform == TargetPlatform.iOS
              ? 'ios'
              : 'android',
        },
      );
      debugPrint('Push токен серверт хадгалагдлаа: ${res.statusCode}');
    } catch (e) {
      debugPrint('Push токен хадгалж чадсангүй: $e');
    }
  }

  static void _openNotifications() {
    if (Get.currentRoute == '/notifications') return;
    final nav = Get.toNamed('/notifications');
    if (nav != null) unawaited(nav);
  }
}
