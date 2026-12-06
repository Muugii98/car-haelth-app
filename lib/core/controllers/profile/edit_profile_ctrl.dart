import 'package:car_health/core/utils/image_pick.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: appController.userName);
  String? avatarPath = appController.avatarPath;

  Future<void> pickAvatar(ImageSource source) async {
    final path = await pickImagePath(source, maxWidth: 800);
    if (path == null) return;
    avatarPath = path;
    update();
  }

  void removeAvatar() {
    avatarPath = null;
    update();
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await appController.updateProfile(
      image: avatarPath,
      body: (avatar) => {'name': name.text.trim(), 'avatar': avatar},
    );
  }

  @override
  void onClose() {
    name.dispose();
    super.onClose();
  }
}
