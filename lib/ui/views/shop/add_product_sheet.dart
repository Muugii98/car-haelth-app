import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_products_ctrl.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/photo_remove_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddProductSheet extends StatelessWidget {
  final ShopProductsController controller;
  const AddProductSheet(this.controller, {super.key});

  InputDecoration _dec(String label, {String? error}) => InputDecoration(
    labelText: label,
    errorText: error,
    filled: true,
    fillColor: C.bg,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: const BorderSide(color: C.border),
    ),
  );

  void _addPhoto() => showImageSourceSheet(
    title: 'Барааны зураг',
    onPick: controller.pickPhoto,
  );

  Widget _photos() => SizedBox(
    height: 84.r,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final (i, path) in controller.photos.indexed)
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 84.r,
                height: 84.r,
                margin: EdgeInsets.only(right: 10.w),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: C.bg,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: C.border),
                ),
                child: PhotoImage(path, width: 84.r, height: 84.r),
              ),
              Positioned(
                top: 0,
                right: 10.w,
                child: PhotoRemoveButton(
                  onTap: () => controller.removePhoto(i),
                ),
              ),
            ],
          ),
        if (controller.photos.length < ShopProductsController.maxPhotos)
          GestureDetector(
            onTap: _addPhoto,
            child: Container(
              width: 84.r,
              height: 84.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: C.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.camera, color: C.orange),
                  SizedBox(height: 4.h),
                  Text(
                    'Зураг',
                    style: TextStyle(
                      color: C.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => GetBuilder<ShopProductsController>(
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        20.h,
        20.w,
        // Гарын өндрийг Get.bottomSheet өөрөө нэмдэг (давхар тооцвол товч дээш хөөгдөнө).
        20.h,
      ),
      // Доод системийн зурвас (home indicator)-аас товчийг холдуулна.
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Бараа нэмэх',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              _photos(),
              SizedBox(height: 16.h),
              TextField(
                controller: controller.name,
                onChanged: (_) => controller.clearError(),
                decoration: _dec('Нэр', error: controller.nameError),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: controller.car,
                decoration: _dec('Тохирох машин (заавал биш)'),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.price,
                      onChanged: (_) => controller.clearError(),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        MoneyInputFormatter(),
                      ],
                      decoration: _dec('Үнэ (₮)', error: controller.priceError),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: TextField(
                      controller: controller.stock,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _dec('Үлдэгдэл'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton('Нэмэх', onPressed: controller.add),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
