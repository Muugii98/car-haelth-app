import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/launch.dart';
import 'package:car_health/core/controllers/authentication/register_ctrl.dart';
import 'package:car_health/core/models/auth/app_role_model.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class RegisterPage extends GetView<RegisterController> {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Бүртгүүлэх'),
    body: GetBuilder<RegisterController>(
      builder: (_) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Шинэ бүртгэл үүсгэх',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8.h),
              Text(
                'Та өөрт тохирох төрлөө сонгоно уу',
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
              SizedBox(height: 16.h),
              _roles(),
              SizedBox(height: 28.h),
              if (controller.isBusiness) ...[
                AuthField(
                  label: controller.businessLabel,
                  hint: controller.roleId == Roles.repair
                      ? 'Жишээ нь: Авто засвар А'
                      : 'Жишээ нь: Дэлгүүр А',
                  icon: Iconsax.shop,
                  controller: controller.shopName,
                  validator: controller.validateShopName,
                ),
                SizedBox(height: 18.h),
              ],
              AuthField(
                label: controller.isBusiness ? 'Хариуцсан хүний нэр' : 'Нэр',
                hint: 'Таны нэр',
                icon: Iconsax.user,
                controller: controller.name,
                validator: validateName,
              ),
              SizedBox(height: 18.h),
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
                autofillHints: const [AutofillHints.newPassword],
                validator: validatePassword,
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
              SizedBox(height: 18.h),
              AuthField(
                label: 'Нууц үг давтах',
                hint: 'Нууц үгээ дахин оруулна уу',
                icon: Iconsax.lock_1,
                controller: controller.confirm,
                obscure: controller.hidePassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                validator: controller.validateConfirm,
              ),
              SizedBox(height: 20.h),
              Semantics(
                checked: controller.agreed,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: controller.toggleAgree,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22.r,
                        height: 22.r,
                        decoration: BoxDecoration(
                          color: controller.agreed
                              ? C.orange
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(7.r),
                          border: Border.all(
                            color: controller.agreeError
                                ? C.danger
                                : controller.agreed
                                ? C.orange
                                : C.muted,
                            width: 2,
                          ),
                        ),
                        child: controller.agreed
                            ? Icon(
                                Iconsax.tick_circle,
                                size: 15.sp,
                                color: C.onBrand,
                              )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Үйлчилгээний нөхцөл болон нууцлалын бодлоготой танилцаж, зөвшөөрч байна.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            height: 1.4,
                            color: controller.agreeError ? C.danger : C.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.only(left: 34.w),
                child: Wrap(
                  spacing: 16.w,
                  runSpacing: 6.h,
                  children: [
                    _legalLink('Үйлчилгээний нөхцөл', termsUrl),
                    _legalLink('Нууцлалын бодлого', privacyUrl),
                  ],
                ),
              ),
              SizedBox(height: 28.h),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  'Бүртгүүлэх',
                  onPressed: controller.submit,
                  loading: controller.loading,
                ),
              ),
              SizedBox(height: 20.h),
              Center(
                child: GestureDetector(
                  onTap: controller.openLogin,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 8.w,
                    ),
                    child: Text.rich(
                      TextSpan(
                        text: 'Бүртгэлтэй юу? ',
                        style: TextStyle(color: C.muted, fontSize: 13.sp),
                        children: [
                          TextSpan(
                            text: 'Нэвтрэх',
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
        ),
      ),
    ),
  );

  /// Хууль эрх зүйн хуудсыг хөтчөөр нээнэ.
  Widget _legalLink(String text, String url) => GestureDetector(
    onTap: () => openExternal(Uri.parse(url)),
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.sp,
          height: 1.4,
          color: C.orange,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: C.orange,
        ),
      ),
    ),
  );

  /// roles хүснэгтээс ирсэн эрхүүдийг сонгох карт болгож харуулна (fat-ийн адил).
  Widget _roles() {
    if (controller.rolesLoading) {
      return const RoleCardsSkeleton();
    }
    if (controller.roles.isEmpty) {
      // Ачаалж чадаагүй бол дахин оролдох; зүгээр хоосон бол зөвхөн мэдэгдэл.
      if (controller.rolesFailed) {
        return LoadError(onRetry: controller.loadRoles);
      }
      return Text(
        'Мэдээлэл олдсонгүй',
        style: TextStyle(color: C.muted, fontSize: 13.sp),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in controller.roles) ...[
          _roleCard(r),
          SizedBox(height: 10.h),
        ],
        if (controller.roleError)
          Text(
            'Бүртгүүлэх төрлөө сонгоно уу',
            style: TextStyle(color: C.danger, fontSize: 12.sp),
          ),
      ],
    );
  }

  IconData _roleIcon(int id) => switch (id) {
    3 => Iconsax.shop,
    5 => Iconsax.setting_2,
    _ => Iconsax.user,
  };

  String _roleHint(AppRole r) {
    if (r.description.isNotEmpty) return r.description;
    return switch (r.id) {
      Roles.shop => 'Сэлбэг зарж, хүсэлтэд үнийн санал өгнө',
      Roles.repair => 'Авто засварын хүсэлтэд санал өгнө',
      _ => 'Сэлбэг хайж, хүсэлт илгээнэ',
    };
  }

  Widget _roleCard(AppRole r) {
    final on = controller.roleId == r.id;
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: on ? C.orangeDark : C.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: on ? C.orange : C.border,
            width: on ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => controller.setRole(r.id),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: C.orange.withValues(alpha: on ? .25 : .12),
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Icon(_roleIcon(r.id), color: C.orange, size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.displayName,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        _roleHint(r),
                        style: TextStyle(color: C.muted, fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
                Icon(
                  on ? Icons.check_circle : Icons.circle_outlined,
                  color: on ? C.orange : C.muted,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
