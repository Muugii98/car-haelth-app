import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Гаражийн машинуудаас сонгох bottom sheet. Машин байхгүй бол "Машин нэмэх" руу чиглүүлнэ.
void showCarPickerSheet({
  required List<Car> cars,
  required int selectedId,
  required void Function(Car) onPick,
}) {
  Get.bottomSheet(
    Container(
      constraints: BoxConstraints(maxHeight: Get.height * .7),
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 8.h),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: const Border(top: BorderSide(color: C.border)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: C.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'Машин сонгох',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 14.h),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in cars)
                    _row(
                      icon: Iconsax.car,
                      title: c.name,
                      subtitle: [
                        if (c.year.isNotEmpty) c.year,
                        if (c.frame.isNotEmpty) c.frame,
                      ].join(' · '),
                      selected: c.id == selectedId,
                      onTap: () {
                        Get.back();
                        onPick(c);
                      },
                    ),
                  _row(
                    icon: Iconsax.add_circle,
                    title: 'Машин нэмэх',
                    onTap: () {
                      Get.back();
                      Get.toNamed('/add-car');
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

Widget _row({
  required IconData icon,
  required String title,
  String subtitle = '',
  bool selected = false,
  required VoidCallback onTap,
}) => Padding(
  padding: EdgeInsets.only(bottom: 10.h),
  child: Material(
    color: selected ? C.orangeDark : const Color(0xFF1C1C1C),
    borderRadius: BorderRadius.circular(16.r),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: selected ? C.orange : C.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: C.orange.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Icon(icon, color: C.orange, size: 22.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                  ],
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: C.orange, size: 22.sp),
          ],
        ),
      ),
    ),
  ),
);
