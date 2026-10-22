import 'dart:async';
import 'dart:convert';

import 'package:lambda/modules/network_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// GET дуудлагын нимгэн кэш давхарга ([NetworkUtil.getNotShowError]-ын оронд).
///
///  1. **Давхар дуудлагыг нэгтгэнэ**: ижил URL+params-тай дуудлага явж байхад дахин дуудвал
///     нэг хүсэлтийн хариуг хуваалцана (апп нээхэд `/api/car/list` 3 удаа дуудагддаг байсан).
///  2. **Богино хугацааны кэш** ([ttl]): сүүлийн амжилттай хариуг тодорхой хугацаанд дахин ашиглана.
///  3. **Офлайн**: сүлжээ тасарсан / сервер 5xx үед сүүлийн амжилттай хариуг (SharedPreferences-д
///     хадгалсан) буцаана, ингэснээр жагсаалт хоосон болохгүй.
///
/// Нэвтрэлтийн алдаа (`status:false`, 401) нь кэш рүү унахгүй, шууд дамжина.
/// Хэрэглэгч солигдох үед [clear]-ийг заавал дуудна.
class ApiCache {
  ApiCache._();

  static const _prefix = 'cache:';
  static final _inflight = <String, Future<dynamic>>{};
  static final _memory = <String, (DateTime, dynamic)>{};

  static String _key(String url, Map? params) {
    if (params == null || params.isEmpty) return url;
    final sorted = params.entries.toList()
      ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
    return '$url?${sorted.map((e) => '${e.key}=${e.value}').join('&')}';
  }

  /// Серверийн хариу хэвийн (status:true/false) эсэх. Үгүй бол (null, 5xx, HTML) алдаа.
  static bool _answered(dynamic res) =>
      res is Map && (res['status'] == true || res['status'] == false);

  /// [force] = true бол кэшийг алгасаж шинээр татна (доош татаж шинэчлэх).
  static Future<dynamic> get(
    NetworkUtil http,
    String url, {
    Map<String, dynamic>? params,
    Duration ttl = Duration.zero,
    bool force = false,
  }) {
    final key = _key(url, params);

    if (!force && ttl > Duration.zero) {
      final hit = _memory[key];
      if (hit != null && DateTime.now().difference(hit.$1) < ttl) {
        return Future.value(hit.$2);
      }
    }
    // Ижил хүсэлт замд яваа бол хуваалцана.
    final running = _inflight[key];
    if (running != null) return running;

    final future = _fetch(http, url, params, key).whenComplete(() {
      _inflight.remove(key);
    });
    _inflight[key] = future;
    return future;
  }

  static Future<dynamic> _fetch(
    NetworkUtil http,
    String url,
    Map<String, dynamic>? params,
    String key,
  ) async {
    final res = await http.getNotShowError(url, params: params);
    if (_answered(res)) {
      if (res['status'] == true) {
        _memory[key] = (DateTime.now(), res);
        unawaited(_save(key, res));
      }
      return res;
    }
    // Сүлжээний алдаа / сервер 5xx → сүүлийн хадгалсан хариу.
    return await _load(key) ?? res;
  }

  static Future<void> _save(String key, dynamic res) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefix$key', jsonEncode(res));
    } catch (_) {}
  }

  static Future<dynamic> _load(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefix$key');
      return raw == null ? null : jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// [prefix]-ээр эхэлсэн кэшийг хүчингүй болгоно (жишээ нь мутаци хийсний дараа).
  static void invalidate(String prefix) =>
      _memory.removeWhere((k, _) => k.startsWith(prefix));

  /// Бүх кэшийг (санах ой + хадгалсан) цэвэрлэнэ: гарах/нэвтрэх үед.
  static Future<void> clear() async {
    _memory.clear();
    _inflight.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
        await prefs.remove(k);
      }
    } catch (_) {}
  }
}
