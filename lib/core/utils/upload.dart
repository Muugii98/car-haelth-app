import 'package:car_health/core/constants/values.dart';
import 'package:dio/dio.dart';

/// Local зургийг серверт байршуулж URL-ийг нь буцаана (POST /api/car-health/upload).
/// Алдаа гарвал null.
Future<String?> uploadImage(String path) async {
  try {
    final res = await Dio().post(
      '$baseUrl/api/car-health/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          path,
          filename: path.split('/').last,
        ),
      }),
      options: Options(
        headers: {'Accept': 'application/json'},
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    final data = res.data;
    if (data is Map && data['status'] == true) {
      return '${data['path']}'.trim();
    }
  } catch (_) {}
  return null;
}

/// Серверт байгаа зураг эсэх: бүтэн URL эсвэл "/uploads/..." (local файл биш).
bool isRemote(String? path) =>
    path != null && (path.startsWith('http') || path.startsWith('/uploads/'));
