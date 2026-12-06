import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/profile/edit_profile_ctrl.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class EditProfilePage extends GetView<EditProfileController> {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Профайл засах', eyebrow: 'Профайл'),
    body: GetBuilder<EditProfileController>(
      builder: (_) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(24.r),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _avatar()),
              SizedBox(height: 24.h),
              AuthField(
                label: 'Нэр',
                hint: 'Таны нэр',
                icon: Iconsax.user,
                controller: controller.name,
                validator: validateName,
              ),
              SizedBox(height: 18.h),
              // Утас нь нэвтрэх эрх тул зөвхөн харуулна.
              Text(
                'Утасны дугаар',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: C.border),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.call, size: 20.sp, color: C.muted),
                    SizedBox(width: 12.w),
                    Text(
                      appController.phone,
                      style: TextStyle(color: C.muted, fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    // Хадгалах товч гүйлгэх хэсэгт орохгүй, доор тогтмол байна.
    bottomNavigationBar: BottomActionBar(
      horizontal: 24,
      child: SizedBox(
        width: double.infinity,
        child: PrimaryButton('Хадгалах', onPressed: controller.save),
      ),
    ),
  );

  Widget _avatar() {
    final path = controller.avatarPath;
    final name = controller.name.text.trim();
    return GestureDetector(
      onTap: _chooseSource,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(32.r),
            child: Container(
              width: 104.r,
              height: 104.r,
              alignment: Alignment.center,
              decoration: const BoxDecoration(gradient: C.brandGradient),
              child: path == null
                  ? Text(
                      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                      style: TextStyle(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.w800,
                        color: C.onBrand,
                      ),
                    )
                  : PhotoImage(path, width: 104.r, height: 104.r),
            ),
          ),
          Positioned(
            right: -6.r,
            bottom: -6.r,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: C.card,
                shape: BoxShape.circle,
                border: Border.all(color: C.bg, width: 3),
              ),
              child: Icon(Iconsax.camera, color: C.orange, size: 18.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _chooseSource() => showImageSourceSheet(
    title: 'Профайл зураг',
    onPick: controller.pickAvatar,
    onRemove: controller.avatarPath != null ? controller.removeAvatar : null,
  );
}
