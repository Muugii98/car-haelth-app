import 'package:dio/dio.dart';
import 'package:get/get.dart' show Get, Inst;
import 'package:car_health/core/utils/network_util.dart';

/// Local зургийг серверт байршуулж URL-ийг нь буцаана (POST /api/car-health/upload).
/// [NetworkUtil]-ийн Dio-гоор явна: baseUrl, Authorization header, 401-ийн
/// боловсруулалт бусад дуудлагатай ижил. Алдаа гарвал null.
Future<String?> uploadImage(String path) async {
  try {
    final res = await Get.find<NetworkUtil>().dio.post(
      '/api/car-health/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          path,
          filename: path.split('/').last,
        ),
      }),
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    final data = res.data;
    if (data is Map && data['status'] == true) {
      // Сервер path өгөөгүй бол "null" гэсэн текстийг зам болгож хадгалахгүй.
      final path = data['path'];
      if (path is String && path.trim().isNotEmpty) return path.trim();
      return null;
    }
  } on DioException catch (e) {
    Get.find<NetworkUtil>().handleUnauthorized(e);
  } catch (_) {}
  return null;
}

/// Олон зургийг дарааллаар байршуулна. Аль нэг нь амжилтгүй бол null.
Future<List<String>?> uploadAll(List<String> paths) async {
  final urls = <String>[];
  for (final path in paths) {
    final url = await uploadImage(path);
    if (url == null) return null;
    urls.add(url);
  }
  return urls;
}

/// Серверт байгаа зураг эсэх: бүтэн URL эсвэл "/uploads/..." (local файл биш).
bool isRemote(String? path) =>
    path != null && (path.startsWith('http') || path.startsWith('/uploads/'));
