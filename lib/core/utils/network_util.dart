import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// [NetworkUtil.getWithStatus]-ын хариу.
class NetResult {
  final int? code;
  final dynamic data;
  const NetResult(this.code, this.data);
}

/// Backend-тэй харилцах HTTP давхарга (Dio).
///
/// - Хүсэлт бүрд secure storage-ийн `jwt`-г Bearer болгон хавсаргана.
/// - Алдааны dialog гаргахгүй: дуудсан тал хариуг (эсвэл null) өөрөө боловсруулна.
/// - 401 ирвэл [onUnauthorized]-ийг дуудна (зөвхөн одоогийн token-оор явсан хүсэлтэд).
class NetworkUtil extends GetxController {
  NetworkUtil({String baseUrl = ''})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          headers: const {
            'X-Requested-With': 'XMLHttpRequest',
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          // Муу сүлжээнд апп удаан гацахгүйн тулд богино timeout.
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      ) {
    // Header-ийг хуваалцсан `dio.options.headers`-д биш, хүсэлт бүрийн өөрийн
    // RequestOptions-д тавина: зэрэг явж буй хүсэлтүүд бие биенийхээ header-ийг
    // өөрчлөхгүй.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, handler) async {
          final jwt = await _readToken();
          o.extra[_tokenKey] = jwt;
          if (jwt.isNotEmpty) {
            o.headers['Authorization'] = 'Bearer $jwt';
          } else {
            o.headers.remove('Authorization');
          }
          handler.next(o);
        },
      ),
    );
  }

  final Dio dio;
  final _storage = const FlutterSecureStorage();

  /// Token хүчингүй (401) болоход дуудагдана: апп session-ийг цэвэрлэж login руу буцаана.
  static void Function()? onUnauthorized;

  static const _tokenKey = 'auth_token';

  /// Санах ойд байгаа token. null бол secure storage-оос нэг удаа уншина.
  String? _token;

  /// Storage гацвал (Android дахин нээхэд тохиолддог) хүсэлтийг бүхэлд нь
  /// зогсоохгүй: 5 сек-ийн дараа token-гүй явуулна, санах ойд хадгалахгүй.
  Future<String> _readToken() async {
    if (_token != null) return _token!;
    try {
      return _token =
          await _storage.read(key: 'jwt').timeout(const Duration(seconds: 5)) ??
          '';
    } on TimeoutException {
      return '';
    }
  }

  /// Token-ийг санах ой болон secure storage-д шинэчилнэ (null/хоосон бол устгана).
  Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      _token = '';
      await _storage.delete(key: 'jwt');
    } else {
      _token = token;
      await _storage.write(key: 'jwt', value: token);
    }
  }

  /// POST; сүлжээний алдаа бол null, серверийн алдаа бол хариуны body.
  Future<dynamic> postNotShowError(String url, Object? body) async {
    try {
      return (await dio.post(url, data: body)).data;
    } on DioException catch (e) {
      _onError('POST', url, e);
      return e.response?.data;
    }
  }

  /// GET хийж статус код болон өгөгдлийг буцаана. Сүлжээний алдаа бол
  /// [NetResult.code] null.
  Future<NetResult> getWithStatus(
    String url, {
    Map<String, dynamic>? params,
  }) async {
    try {
      final r = await dio.get(url, queryParameters: params);
      return NetResult(r.statusCode, r.data);
    } on DioException catch (e) {
      _onError('GET', url, e);
      return NetResult(e.response?.statusCode, e.response?.data);
    }
  }

  void _onError(String method, String url, DioException e) {
    // Зөвхөн debug-д, body-гүй (утас, нэр, token агуулж болзошгүй).
    if (kDebugMode) {
      // unknown үед жинхэнэ шалтгааныг (SocketException гэх мэт) харуулна.
      final why = e.type == DioExceptionType.unknown ? ' (${e.error})' : '';
      debugPrint(
        '$method $url -> ${e.response?.statusCode ?? e.type.name}$why',
      );
    }
    handleUnauthorized(e);
  }

  /// 401 бол [onUnauthorized]. Logout-оос өмнө илгээсэн хүсэлтийн хоцорсон 401
  /// шинээр нэвтэрсэн хэрэглэгчийг гаргахгүй: одоогийн token-оор явсанд л хариулна.
  void handleUnauthorized(DioException e) {
    if (e.response?.statusCode != 401) return;
    final sent = e.requestOptions.extra[_tokenKey];
    if (sent is String && sent.isNotEmpty && sent == _token) {
      _expiredAt = DateTime.now();
      onUnauthorized?.call();
    }
  }

  static DateTime? _expiredAt;

  /// Session саяхан (10 секундын дотор) дуусч, login руу шилжсэн эсэх. Тэр үед
  /// замд байсан үйлдлүүдийн "Алдаа гарлаа" dialog-ийг харуулахгүй.
  static bool get sessionJustExpired =>
      _expiredAt != null &&
      DateTime.now().difference(_expiredAt!) < const Duration(seconds: 10);

  /// Хэрэглэгч дахин нэвтрэхийг оролдоход дуудна: тэр үеийн алдаа харагдана.
  static void clearExpired() => _expiredAt = null;
}
