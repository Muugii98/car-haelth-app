import 'package:car_health/core/utils/api_cache.dart';

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lambda/modules/network_util.dart';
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
  String requestTitle = 'Урд гэрэл, баруун тал';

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

  // ---- Эрх (roles хүснэгтийн id): 2 = хэрэглэгч, 3 = дэлгүүр, 5 = засварын газар ----
  static const roleUser = 2;
  static const roleShop = 3;
  static const roleRepair = 5;

  int role = roleUser;

  /// Дэлгүүр эсвэл засварын газар (`shops` хүснэгтэд бүртгэлтэй бизнес).
  bool get isShop => role == roleShop || role == roleRepair;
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
    final u = (res['data'] ?? {}) as Map;
    await _setToken(res['token'] as String?);
    await _saveSession(res);
    applyUser(u);
  }

  /// Профайл хадгалсны дараах шинэ `data`-г session-д хадгалж, төлөвийг шинэчилнэ.
  Future<void> saveUserFromApi(Map u) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    final old = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map;
    await _saveSession({'data': u, 'token': old['token']});
    applyUser(u);
  }

  /// Backend-ийн `data` (хэрэглэгч + дэлгүүр)-ээр төлвийг шинэчилнэ.
  void applyUser(Map u) {
    final shop = u['shop'] as Map?;
    role = (u['role'] as num?)?.toInt() ?? roleUser;
    login(
      phone: '${u['phone'] ?? ''}',
      name: u['name'] as String?,
      shop: shop?['name'] as String?,
      address: shop?['address'] as String?,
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
    logout();
    Get.offAllNamed('/login');
    Get.snackbar('Нэвтрэх', 'Нэвтрэх хугацаа дууссан байна. Дахин нэвтэрнэ үү');
    _expiring = false;
  }

  static const _sessionKey = 'session';

  /// NetworkUtil дуудлага бүрд secure storage-ийн `jwt`-г Bearer болгон хавсаргана.
  Future<void> _setToken(String? token) => (token == null || token.isEmpty)
      ? _storage.delete(key: 'jwt')
      : _storage.write(key: 'jwt', value: token);

  Future<void> _saveSession(Map<String, dynamic> res) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(res));
  }

  /// Хадгалсан session-оор автоматаар нэвтэрнэ. Нэвтэрсэн бол эрхийг ('/main' эсвэл
  /// '/shop-dashboard') буцаана, үгүй бол null. Token хүчингүй бол цэвэрлэнэ;
  /// сүлжээ байхгүй үед хадгалсан өгөгдлөөр үргэлжлүүлнэ.
  Future<String?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      var res = jsonDecode(raw) as Map<String, dynamic>;
      await _setToken(res['token'] as String?);
      final fresh = await _http.getNotShowError('/api/auth/me');
      if (fresh is Map<String, dynamic>) {
        if (fresh['status'] == true) {
          res = {'data': fresh['data'], 'token': res['token']};
          await _saveSession(res);
        } else if (fresh['status'] == false) {
          // token хүчингүй / хугацаа дууссан
          await _clearSession();
          return null;
        }
        // бусад (сервер 5xx гэх мэт): хадгалсан өгөгдлөөр үргэлжилнэ
      }
      // fresh == null → сүлжээ байхгүй: хадгалсан өгөгдлөөр үргэлжилнэ
      final u = (res['data'] ?? {}) as Map;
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

  void logout() {
    ApiCache.clear();
    _clearSession();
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
    update();
  }
}
