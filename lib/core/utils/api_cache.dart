import 'dart:async';
import 'dart:convert';

import 'package:car_health/core/utils/network_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// GET дуудлагын нимгэн кэш давхарга ([NetworkUtil.getWithStatus] дээр).
///
///  1. **Давхар дуудлагыг нэгтгэнэ**: ижил URL+params-тай дуудлага явж байхад дахин дуудвал
///     нэг хүсэлтийн хариуг хуваалцана (апп нээхэд `/api/car/list` 3 удаа дуудагддаг байсан).
///  2. **Богино хугацааны кэш** ([ttl]): сүүлийн амжилттай хариуг тодорхой хугацаанд дахин ашиглана.
///  3. **Офлайн**: сүлжээ тасарсан / сервер 5xx үед сүүлийн амжилттай хариуг (SharedPreferences-д
///     хадгалсан) буцаана, ингэснээр жагсаалт хоосон болохгүй.
///
/// Зөвхөн сүлжээний алдаа (статус кодгүй) эсвэл 5xx үед кэш рүү унана; 401/403/404/422
/// зэрэг клиентийн алдаа шууд дамжина.
/// Хэрэглэгч солигдох үед [clear]-ийг заавал дуудна.
class ApiCache {
  ApiCache._();

  static const _prefix = 'cache:';
  static final _inflight = <String, Future<dynamic>>{};
  static final _memory = <String, (DateTime, dynamic)>{};

  /// [clear] бүрд нэмэгдэнэ: logout-оос өмнө эхэлсэн хүсэлтийн хариу шинэ
  /// хэрэглэгчийн кэшид бичигдэхгүй.
  static int _generation = 0;

  static String _key(String url, Map? params) {
    if (params == null || params.isEmpty) return url;
    final sorted = params.entries.toList()
      ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
    return '$url?${sorted.map((e) => '${e.key}=${e.value}').join('&')}';
  }

  /// Сүлжээ тасарсан (код байхгүй) эсвэл сервер 5xx: кэш рүү унах нөхцөл.
  static bool _unreachable(int? code) => code == null || code >= 500;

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
    // Ижил хүсэлт замд яваа бол хуваалцана. [force] үед (мутацийн дараа)
    // өмнө эхэлсэн хүсэлтийн хуучин хариуг ашиглахгүй.
    final running = _inflight[key];
    if (running != null && !force) return running;

    late final Future<dynamic> future;
    future = _fetch(http, url, params, key).whenComplete(() {
      // Шинэ (force) хүсэлт орлуулсан бол түүнийг устгахгүй.
      if (identical(_inflight[key], future)) _inflight.remove(key);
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
    final gen = _generation;
    final r = await http.getWithStatus(url, params: params);
    final code = r.code;
    final res = r.data;
    // Энэ хооронд [clear] (logout) дуудагдсан: өмнөх хэрэглэгчийн хариуг
    // хэнд ч буцаахгүй.
    if (gen != _generation) return null;
    if (!_unreachable(code)) {
      if (res is Map && res['status'] == true) {
        _memory[key] = (DateTime.now(), res);
        unawaited(_save(key, res, gen));
      }
      return res;
    }
    // Сүлжээний алдаа / сервер 5xx → сүүлийн хадгалсан хариу.
    return await _load(key) ?? res;
  }

  static Future<void> _save(String key, dynamic res, int gen) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (gen != _generation) return; // logout-ийн дараа дискэнд бичихгүй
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
    _generation++;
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
