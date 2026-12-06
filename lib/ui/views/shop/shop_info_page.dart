import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_info_ctrl.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopInfoPage extends GetView<ShopInfoController> {
  const ShopInfoPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Дэлгүүрийн мэдээлэл', eyebrow: 'Профайл'),
    body: GetBuilder<ShopInfoController>(
      builder: (_) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(24.r),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _logo()),
              SizedBox(height: 24.h),
              AuthField(
                label: 'Дэлгүүрийн нэр',
                hint: 'Жишээ нь: Дэлгүүр А',
                icon: Iconsax.shop,
                controller: controller.shop,
                validator: controller.validateShop,
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Байршил',
                hint: 'Газрын зургаас сонгох',
                icon: Iconsax.location,
                controller: controller.address,
                validator: controller.validateAddress,
                maxLines: 2,
                readOnly: true,
                onTap: controller.pickOnMap,
                suffix: Icon(Iconsax.map_1, color: C.orange, size: 20.sp),
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Хариуцсан хүний нэр',
                hint: 'Таны нэр',
                icon: Iconsax.user,
                controller: controller.contact,
                validator: validateName,
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Холбоо барих утас',
                hint: 'Хэрэглэгчид харагдана · ${appController.phone}',
                icon: Iconsax.call,
                controller: controller.contactPhone,
                validator: validateOptionalPhone,
                keyboardType: TextInputType.phone,
                maxLength: 8,
                digitsOnly: true,
              ),
              SizedBox(height: 18.h),
              // Нэвтрэх утас нь өөрчлөгдөхгүй тул энд зөвхөн харуулна.
              Text(
                'Нэвтрэх утас',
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
              SizedBox(height: 18.h),
              Text(
                'Тайлбар',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: controller.description,
                maxLines: 4,
                maxLength: 200,
                decoration: InputDecoration(
                  hintText: 'Дэлгүүрийн тухай товч мэдээлэл',
                  filled: true,
                  fillColor: C.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    borderSide: const BorderSide(color: C.border),
                  ),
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

  Widget _logo() => GestureDetector(
    onTap: _chooseSource,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26.r),
          child: Container(
            width: 104.r,
            height: 104.r,
            color: C.card,
            child: controller.logoPath == null
                ? Icon(Iconsax.shop, color: C.muted, size: 40.sp)
                : PhotoImage(controller.logoPath!),
          ),
        ),
        Positioned(
          right: -6.r,
          bottom: -6.r,
          child: Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              gradient: C.brandGradient,
              shape: BoxShape.circle,
              border: Border.all(color: C.bg, width: 3),
            ),
            child: Icon(Iconsax.camera, color: C.onBrand, size: 18.sp),
          ),
        ),
      ],
    ),
  );

  void _chooseSource() => showImageSourceSheet(
    title: 'Дэлгүүрийн лого',
    onPick: controller.pickLogo,
    onRemove: controller.logoPath != null ? controller.removeLogo : null,
    removeLabel: 'Лого устгах',
  );
}
