import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lambda/modules/network_util.dart';

class EditProfileController extends GetxController {
  final NetworkUtil _http = Get.find();
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: appController.userName);
  String? avatarPath = appController.avatarPath;

  String? validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null;

  Future<void> pickAvatar(ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (f == null) return;
      avatarPath = f.path;
      update();
    } catch (_) {
      Get.snackbar('Зураг', 'Зураг сонгож чадсангүй');
    }
  }

  void removeAvatar() {
    avatarPath = null;
    update();
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    showLoading();
    var avatar = avatarPath;
    if (avatar != null && !isRemote(avatar)) {
      avatar = await uploadImage(avatar);
      if (avatar == null) return _fail();
    }
    final res = await _http.postNotShowError('/api/profile/update', {
      'name': name.text.trim(),
      'avatar': avatar ?? '',
    });
    if (res is! Map || res['status'] != true) return _fail();
    await appController.saveUserFromApi(res['data'] as Map);
    hideLoading();
    Get.back();
    await showResultDialog(
      success: true,
      title: '${res['msg'] ?? 'Амжилттай хадгаллаа'}',
    );
  }

  Future<void> _fail() async {
    hideLoading();
    await showResultDialog(success: false, title: 'Алдаа гарлаа');
  }

  @override
  void onClose() {
    name.dispose();
    super.onClose();
  }
}
