import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/authentication/login_ctrl.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: GetBuilder<LoginController>(
        builder: (_) => LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 48.h),
              // Агуулгыг дэлгэцийн голд байрлуулна.
              child: Center(child: _form()),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _form() => Form(
    key: controller.formKey,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Image.asset('assets/images/logo.png', height: 28.h)),
        SizedBox(height: 32.h),
        Text(
          'Тавтай морил',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Бүртгэлтэй утасны дугаараараа нэвтэрнэ үү.',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 13.sp),
        ),
        SizedBox(height: 32.h),
        AuthField(
          label: 'Утасны дугаар',
          hint: '99112233',
          icon: Iconsax.call,
          controller: controller.phone,
          keyboardType: TextInputType.phone,
          maxLength: 8,
          digitsOnly: true,
          validator: validatePhone,
        ),
        SizedBox(height: 18.h),
        AuthField(
          label: 'Нууц үг',
          hint: 'Нууц үгээ оруулна уу',
          icon: Iconsax.lock_1,
          controller: controller.password,
          obscure: controller.hidePassword,
          validator: validatePassword,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => controller.submit(),
          suffix: IconButton(
            tooltip: controller.hidePassword
                ? 'Нууц үг харуулах'
                : 'Нууц үг нуух',
            onPressed: controller.toggleEye,
            icon: Icon(
              controller.hidePassword ? Iconsax.eye_slash : Iconsax.eye,
              color: C.muted,
              size: 20.sp,
            ),
          ),
        ),
        SizedBox(height: 28.h),
        PrimaryButton(
          'Нэвтрэх',
          onPressed: controller.submit,
          loading: controller.loading,
        ),
        SizedBox(height: 20.h),
        Center(
          child: GestureDetector(
            onTap: controller.openRegister,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
              child: Text.rich(
                TextSpan(
                  text: 'Бүртгэлгүй юу? ',
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                  children: [
                    TextSpan(
                      text: 'Бүртгүүлэх',
                      style: TextStyle(
                        color: C.orange,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
