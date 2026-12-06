import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/garage/garage_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/garage/car_card.dart';
import 'package:car_health/ui/views/component/dashed_button.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class GaragePage extends GetView<GarageController> {
  const GaragePage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<GarageController>(
    builder: (_) => ListView(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
      children: [
        Text('Миний гараж', style: titleStyle),
        SizedBox(height: 10.h),
        Text(
          'Машинаа бүртгүүлбэл зөвхөн тохирох сэлбэгүүд харагдана.',
          style: TextStyle(color: C.muted, fontSize: 13.sp, height: 1.4),
        ),
        SizedBox(height: 20.h),
        if (controller.loading)
          const CarCardsSkeleton()
        else if (controller.failed && controller.cars.isEmpty)
          LoadError(onRetry: controller.retry)
        else if (controller.cars.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 18.h, top: 10.h),
            child: Column(
              children: [
                Icon(Iconsax.car, color: C.orange, size: 44.sp),
                SizedBox(height: 12.h),
                Text(
                  'Машин бүртгээгүй байна',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Машинаа нэмээд өөрт тохирох сэлбэгийг хурдан ол.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
              ],
            ),
          ),
        for (
          var i = 0;
          i < (controller.loading ? 0 : controller.cars.length);
          i++
        ) ...[
          CarCard(
            car: controller.cars[i],
            active: i == controller.active,
            onSelect: () => controller.select(i),
            onDelete: () => controller.remove(i),
          ),
          SizedBox(height: 14.h),
        ],
        DashedButton(label: 'Машин нэмэх', onTap: controller.openAddCar),
        SizedBox(height: 14.h),
        AppCard(
          onTap: () => Get.toNamed('/reminders'),
          child: Row(
            children: [
              Icon(Iconsax.calendar_1, color: C.orange, size: 22.sp),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  'Сануулга: тос, даатгал, татвар, үзлэг',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Iconsax.arrow_right_3, color: C.muted),
            ],
          ),
        ),
      ],
    ),
  );
}
