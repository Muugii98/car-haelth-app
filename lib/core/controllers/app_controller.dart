import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/core/controllers/garage/car_service.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/upload.dart';

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Апп-ын нийтлэг төлөв (mock).
class AppController extends GetxController {
  static AppController get instance => Get.find();

  final NetworkUtil _http = Get.find();
  final _storage = const FlutterSecureStorage();

  /// Дансны үлдэгдэл (₮) болон цуглуулсан бонус оноо (mock).
  int balance = 0;
  int bonus = 0;
  static const bonusPercent = 1;

  /// Сүүлд илгээсэн хүсэлтийн гарчиг (төлбөрийн хуудсанд харагдана).
  String requestTitle = '';

  String userName = '';
  String? avatarPath;
  String phone = '';
  bool get loggedIn => phone.isNotEmpty;

  /// Тест/review данс (App Store, Google Play шалгагчид). Зөвхөн энэ дугаарт
  /// "Бүртгэл устгах" товч харагдана.
  static const testerPhone = '00000000';
  bool get isTester => phone == testerPhone;

  String shopName = '';
  String shopAddress = '';
  double? shopLat, shopLng;
  String shopDescription = '';
  String shopContactPhone = '';
  String? shopLogoPath;

  // ---- Эрх: [Roles]-ийн товчлол ----
  static const roleUser = Roles.user;
  static const roleShop = Roles.shop;
  static const roleRepair = Roles.repair;

  int role = roleUser;

  /// Дэлгүүр эсвэл засварын газар (`shops` хүснэгтэд бүртгэлтэй бизнес).
  bool get isShop => Roles.isBusiness(role);
  bool get isRepair => role == roleRepair;

  /// Эрхэд тохирох үндсэн дэлгэц. Апп-д нэвтрэх эрхгүй бол null.
  static String? homeRouteOf(int role) => switch (role) {
    roleUser => '/main',
    roleShop || roleRepair => '/shop-dashboard',
    _ => null,
  };

  String? get homeRoute => homeRouteOf(role);

  void login({
    required String phone,
    String? name,
    String? shop,
    String? address,
  }) {
    this.phone = phone;
    shopName = shop ?? '';
    shopAddress = address ?? '';
    userName = (name == null || name.isEmpty) ? 'Хэрэглэгч' : name;
    update();
  }

  /// Backend-ийн {data, token} хариугаар нэвтэрнэ.
  Future<void> loginFromApi(Map<String, dynamic> res) async {
    await ApiCache.clear(); // өмнөх хэрэглэгчийн кэшийг цэвэрлэнэ
    final u = res['data'] is Map ? res['data'] as Map : const {};
    await _setToken(strOrNull(res['token']));
    await _saveSession(u);
    applyUser(u);
  }

  /// Login/register-ийн амжилттай хариугаар нэвтэрч, эрхэд тохирох нүүр
  /// дэлгэцийг буцаана. Апп-д нэвтрэх эрхгүй (үл мэдэгдэх role) бол session-ийг
  /// цэвэрлээд null буцаана.
  Future<String?> signIn(Map res) async {
    await loginFromApi(Map<String, dynamic>.from(res));
    final route = homeRoute;
    if (route == null) await logout();
    return route;
  }

  /// Профайл хадгалсны дараах шинэ `data`-г session-д хадгалж, төлөвийг шинэчилнэ.
  /// Профайл (хэрэглэгч эсвэл дэлгүүр) шинэчилнэ: [image] локал файл бол эхлээд
  /// upload хийж, URL-ийг [body]-д өгөөд `/api/profile/update` руу илгээнэ.
  /// Амжилттай бол session хадгалж, хуудсыг хаагаад амжилтын dialog; үгүй бол
  /// алдааны dialog. Loading алдаа гарсан ч хаагдана.
  Future<void> updateProfile({
    String? image,
    required Map<String, dynamic> Function(String image) body,
  }) async {
    Map? res;
    try {
      res = await runWithLoading(() async {
        var url = image;
        if (url != null && !isRemote(url)) {
          url = await uploadImage(url);
          if (url == null) return null;
        }
        final r = await _http.postNotShowError(
          '/api/profile/update',
          body(url ?? ''),
        );
        if (r is! Map || r['status'] != true || r['data'] is! Map) return null;
        await saveUserFromApi(r['data'] as Map);
        return r;
      });
    } catch (e) {
      debugPrint('updateProfile алдаа: $e');
    }
    if (res == null) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    Get.back();
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Амжилттай хадгаллаа'}',
    );
  }

  Future<void> saveUserFromApi(Map u) async {
    await _saveSession(u);
    applyUser(u);
  }

  /// Backend-ийн `data` (хэрэглэгч + дэлгүүр)-ээр төлвийг шинэчилнэ.
  void applyUser(Map u) {
    final shop = mapOrNull(u['shop']);
    role = toIntOrNull(u['role']) ?? roleUser;
    login(
      phone: '${u['phone'] ?? ''}',
      name: strOrNull(u['name']),
      shop: strOrNull(shop?['name']),
      address: strOrNull(shop?['address']),
    );
    avatarPath = _nonEmpty(u['avatar']);
    shopLogoPath = _nonEmpty(shop?['logo']);
    shopDescription = '${shop?['description'] ?? ''}';
    shopContactPhone = '${shop?['contact_phone'] ?? ''}';
    shopLat = double.tryParse('${shop?['lat'] ?? ''}');
    shopLng = double.tryParse('${shop?['lng'] ?? ''}');
    update();
  }

  String? _nonEmpty(Object? v) {
    final s = '${v ?? ''}'.trim();
    return s.isEmpty ? null : s;
  }

  @override
  void onInit() {
    super.onInit();
    NetworkUtil.onUnauthorized = _onUnauthorized;
  }

  bool _expiring = false;

  /// Token хүчингүй болсон (401) үед session-ийг цэвэрлээд login руу буцаана.
  Future<void> _onUnauthorized() async {
    if (!loggedIn || _expiring) return;
    _expiring = true;
    try {
      await logout();
      unawaited(Get.offAllNamed('/login'));
      Get.snackbar(
        'Нэвтрэх',
        'Нэвтрэх хугацаа дууссан байна. Дахин нэвтэрнэ үү',
      );
    } finally {
      _expiring = false;
    }
  }

  static const _sessionKey = 'session';

  /// NetworkUtil дуудлага бүрд secure storage-ийн `jwt`-г Bearer болгон хавсаргана.
  /// Token зөвхөн secure storage-д хадгалагдана (SharedPreferences-д биш).
  Future<void> _setToken(String? token) => _http.setToken(token);

  /// Зөвхөн хэрэглэгчийн `data`-г (token-гүй) SharedPreferences-д хадгална.
  Future<void> _saveSession(Map u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode({'data': u}));
  }

  /// Хадгалсан session-оор автоматаар нэвтэрнэ. Нэвтэрсэн бол эрхийг ('/main' эсвэл
  /// '/shop-dashboard') буцаана, үгүй бол null. Token хүчингүй бол цэвэрлэнэ;
  /// сүлжээ байхгүй үед хадгалсан өгөгдлөөр үргэлжлүүлнэ.
  Future<String?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      final saved = jsonDecode(raw);
      if (saved is! Map) throw const FormatException('session');
      var u = saved['data'] is Map ? saved['data'] as Map : const {};

      // Хуучин хувилбар token-ийг prefs-д хадгалдаг байсан: secure storage руу
      // шилжүүлээд prefs-ээс устгана.
      final legacyToken = saved['token'];
      if (legacyToken is String && legacyToken.isNotEmpty) {
        await _setToken(legacyToken);
        await _saveSession(u);
      }
      final token = await _storage.read(key: 'jwt');
      if (token == null || token.isEmpty) {
        await _clearSession();
        return null;
      }

      final me = await _http.getWithStatus('/api/auth/me');
      final code = me.code;
      final fresh = me.data;
      if (code == 401 || code == 403) {
        // token хүчингүй / хугацаа дууссан
        await _clearSession();
        return null;
      }
      if (code != null && code < 500) {
        if (fresh is Map && fresh['status'] == true && fresh['data'] is Map) {
          u = fresh['data'] as Map;
          await _saveSession(u);
        } else if (fresh is Map && fresh['status'] == false) {
          await _clearSession();
          return null;
        }
      }
      // Сүлжээ байхгүй (code == null) эсвэл сервер 5xx: хадгалсан өгөгдлөөр
      // үргэлжилнэ.
      applyUser(u);
      // Эрхэд тохирох дэлгэц (apps-д нэвтрэх эрхгүй бол сессийг цэвэрлэнэ)
      final route = homeRoute;
      if (route == null) {
        await _clearSession();
        return null;
      }
      return route;
    } catch (_) {
      await _clearSession();
      return null;
    }
  }

  Future<void> _clearSession() async {
    await _setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  void topUp(int amount) {
    balance += amount;
    update();
  }

  /// "Гарах уу?" гэж асуугаад зөвшөөрвөл гарч login руу шилжинэ (профайл,
  /// дэлгүүрийн самбар хоёулаа ашиглана).
  Future<void> confirmLogout() async {
    final sure = await confirmDialog(
      title: 'Гарах уу?',
      message: 'Дахин нэвтрэхдээ утас, нууц үгээ оруулна.',
      confirmLabel: 'Гарах',
      danger: true,
    );
    if (!sure) return;
    await logout();
    unawaited(Get.offAllNamed('/login'));
  }

  /// Session, token, кэшийг цэвэрлэнэ. Төлөвийг шууд хоосолж, дискийн цэвэрлэгээг
  /// хүлээнэ (дуудагч `await` хийж болно).
  Future<void> logout() async {
    final pending = Future.wait([ApiCache.clear(), _clearSession()]);
    phone = '';
    userName = '';
    avatarPath = null;
    shopName = '';
    shopAddress = '';
    shopLat = shopLng = null;
    shopDescription = '';
    shopContactPhone = '';
    role = roleUser;
    shopLogoPath = null;
    balance = 0;
    bonus = 0;
    requestTitle = '';
    if (Get.isRegistered<CarService>()) CarService.to.reset();
    update();
    try {
      await pending;
    } catch (e) {
      // Диск цэвэрлэхэд алдаа гарсан ч санах ойн төлөв аль хэдийн хоосон тул
      // гаралтыг (login руу шилжих) зогсоохгүй.
      debugPrint('logout цэвэрлэгээний алдаа: $e');
    }
  }
}
