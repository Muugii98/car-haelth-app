import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';

/// Зураг сонгох bottom sheet: сангаас / камераар / (байвал) устгах.
void showImageSourceSheet({
  required String title,
  required void Function(ImageSource source) onPick,
  VoidCallback? onRemove,
  String removeLabel = 'Зураг устгах',
}) => Get.bottomSheet(
  Container(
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
            title,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 14.h),
          _Option(
            icon: Iconsax.gallery,
            label: 'Зургийн сангаас сонгох',
            onTap: () {
              Get.back();
              onPick(ImageSource.gallery);
            },
          ),
          SizedBox(height: 10.h),
          _Option(
            icon: Iconsax.camera,
            label: 'Камераар авах',
            onTap: () {
              Get.back();
              onPick(ImageSource.camera);
            },
          ),
          if (onRemove != null) ...[
            SizedBox(height: 10.h),
            _Option(
              icon: Iconsax.trash,
              label: removeLabel,
              color: const Color(0xFFFF5C5C),
              onTap: () {
                Get.back();
                onRemove();
              },
            ),
          ],
          SizedBox(height: 10.h),
        ],
      ),
    ),
  ),
  backgroundColor: Colors.transparent,
);

class _Option extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Option({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = C.orange,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF1C1C1C),
    borderRadius: BorderRadius.circular(16.r),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: C.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Icon(icon, color: color, size: 22.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: color == C.orange ? C.text : color,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: C.muted, size: 22.sp),
          ],
        ),
      ),
    ),
  );
}
