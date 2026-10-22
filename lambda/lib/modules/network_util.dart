import 'dart:ui';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as secure;
import 'package:get/get.dart';

BaseOptions options = new BaseOptions(
  headers: {
    "X-Requested-With": "XMLHttpRequest",
    "Accept": "application/json",
    "Content-Type": "application/json; charset=UTF-8"
  },
  // Муу сүлжээнд апп 100 секунд гацахгүйн тулд богино timeout.
  connectTimeout: Duration(seconds: 15),
  receiveTimeout: Duration(seconds: 30),
  sendTimeout: Duration(seconds: 30),
);

class NetworkUtil extends GetxController {
  static NetworkUtil instance = Get.find();

  final storage = new secure.FlutterSecureStorage();

  /// Token хүчингүй (401) болоход дуудагдана. Апп энд session-ийг цэвэрлэж login руу буцаана.
  static void Function()? onUnauthorized;

  void _log(String method, String url, DioException e) {
    print('$method $url -> ${e.response?.statusCode} ${e.response?.data}');
    if (e.response?.statusCode == 401) onUnauthorized?.call();
  }

  Dio dio = new Dio(options);

  initNetwork(baseUrl) {
    options.baseUrl = baseUrl;
  }

  setHeader(lang) {
    options.headers = {
      'lang': lang,
    };
    print('lang --------$lang');
  }

  // ⚠️ Өмнө нь дуудлага бүрд `dio.interceptors.add(InterceptorsWrapper(...))`
  // хийж JWT header тохируулдаг байсан — гэвч интерсептор хэзээ ч
  // цэвэрлэгддэггүй байсан тул апп нээлттэй байх тусам (жолоочийн бүтэн
  // ээлж гэх мэт) `dio.interceptors` жагсаалт хязгааргүй өсөж, дуудлага
  // бүр өссөн жагсаалтаар дамжих болж аажмаар удаашрал үүсгэдэг байсан.
  // Одоо header-ийг шууд `dio.options.headers`-д тохируулж, интерсептор
  // огт нэмэхгүй (давтагдал/өсөлт байхгүй).
  Future<void> _applyAuthHeader() async {
    String jwt = await storage.read(key: 'jwt') ?? "";
    if (jwt != "") {
      dio.options.headers["Authorization"] = "Bearer $jwt";
    } else {
      dio.options.headers.remove("Authorization");
    }
  }

  handleError(DioException e, String url) {
    print('handle url ------$url');
    print('handle error ------${e.response}');
    if (e.response?.statusCode != 401) {
      // Апп-ын хар ногоон dialog загвар (fat-app BrandDialog) — lambda нь
      // app-ын values.dart-ыг импортлох боломжгүй тул өнгийг энд шууд бичив.
      const Color brandGreen = Color(0xff0e3f38);
      const Color brandGold = Color(0xffe8b84f);
      const Color brandDanger = Color(0xffFF8A8A);
      Get.dialog(
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      brandGreen.withValues(alpha: 0.28)
                    ],
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.22)),
                ),
                padding: EdgeInsets.fromLTRB(22, 24, 22, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: brandDanger.withValues(alpha: 0.14),
                        border: Border.all(
                            color: brandDanger.withValues(alpha: 0.45)),
                      ),
                      child: Icon(Icons.error_outline,
                          color: brandDanger, size: 28),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Алдаа гарлаа",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 10),
                    Text(
                      e.message ?? '',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 14,
                          height: 1.4),
                    ),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandGold,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          "Ойлголоо",
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: brandGreen),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    print('DioException --- ${e.message}');

    //GLOBAL ERROR HANDLER will be here
  }

  Future<dynamic> get(String url, {dynamic params, String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }

    try {
      await _applyAuthHeader();

      var response = await dio.get(
        url,
        queryParameters: params ??
            null, /*options: buildCacheOptions(Duration(days: 7), forceRefresh: true),*/
      );
      return response.data;
    } on DioException catch (e) {
      _log('GET', url, e);
      handleError(e, url);
      if (e.response != null) {
        return e.response?.data;
      } else {
        return null;
      }
    }
  }

  Future<dynamic> post(String url, body, {String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }
    try {
      await _applyAuthHeader();
      var response = await dio.post(url, data: body);
      return response.data;
    } on DioException catch (e) {
      _log('POST', url, e);
      handleError(e, url);
      if (e.response != null) {
        return e.response?.data;
      } else {
        return null;
      }
    }
  }

  /// [post]-тай ижил боловч алдааны dialog гаргахгүй; дуудсан тал өөрөө
  /// боловсруулна. Сүлжээний алдаа гарвал null.
  Future<dynamic> postNotShowError(String url, body, {String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }
    try {
      await _applyAuthHeader();
      var response = await dio.post(url, data: body);
      return response.data;
    } on DioException catch (e) {
      _log('POST', url, e);
      return e.response?.data;
    }
  }

  Future<dynamic> getNotShowError(String url,
      {dynamic params, String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }

    try {
      await _applyAuthHeader();

      var response = await dio.get(
        url,
        queryParameters: params ??
            null, /*options: buildCacheOptions(Duration(days: 7), forceRefresh: true),*/
      );
      return response.data;
    } on DioException catch (e) {
      _log('GET', url, e);
      return e.response?.data;
    }
  }

  Future<dynamic> post_(String url, body,
      {String? base, bool cache = true}) async {
    if (base != null) {
      options.baseUrl = base;
    }

    try {
      await _applyAuthHeader();
      String jwt = await storage.read(key: 'jwt') ?? "";
      if (jwt != "") {
        print("Bearer $jwt");
        dio.options.headers["content-type"] = "application/json; charset=UTF-8";
      }
      if (cache) {
        var response = await dio.post(
          url,
          data:
              body, /*options: buildCacheOptions(Duration(days: 7), forceRefresh: true)*/
        );

        return response.data;
      } else {
        var response = await dio.post(
          url,
          data:
              body, /*options: buildCacheOptions(Duration(days: 0), forceRefresh: true)*/
        );
        return response.data;
      }
    } on DioException catch (e) {
      handleError(e, url);
      return e;
    }
  }

  Future<dynamic> getTranslate(String url,
      {dynamic params, String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }

    try {
      await _applyAuthHeader();
      var response = await dio.get(
        url,
        queryParameters: params ??
            null, /*options: buildCacheOptions(Duration(days: 7), forceRefresh: true),*/
      );

      return response.data;
    } on DioException catch (e) {
      print('translate dio error ----$e');
    }
  }

  Future<dynamic> deleteUploadFile(String path, {String? base}) async {
    if (base != null) {
      options.baseUrl = base;
    }
    try {
      await _applyAuthHeader();
      var response = await dio.get(
        '/api/fat/profile/delete-file-from-server?path=$path',
      );
      print('delete upload from server result ----- $response');
    } on DioException catch (e) {
      handleError(e, 'delete url');
    }
  }
}
