import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Камер/галерейгаас нэг зураг сонгож замыг буцаана. Цуцалбал эсвэл алдаа гарвал
/// null (алдааны үед snackbar харуулна).
Future<String?> pickImagePath(
  ImageSource source, {
  double maxWidth = 1280,
  int imageQuality = 80,
  String errorTitle = 'Зураг',
}) async {
  try {
    final f = await ImagePicker().pickImage(
      source: source,
      maxWidth: maxWidth,
      imageQuality: imageQuality,
    );
    return f?.path;
  } catch (_) {
    Get.snackbar(errorTitle, 'Зураг сонгож чадсангүй');
    return null;
  }
}
