import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Ачаалал амжилтгүй болсон үеийн мэдэгдэл + "Дахин оролдох" товч.
/// "Өгөгдөл байхгүй" төлвөөс ялгаж харуулна (офлайн үед хэрэглэгч давхар
/// бүртгэл үүсгэхээс сэргийлнэ).
class LoadError extends StatelessWidget {
  final VoidCallback onRetry;
  final String message;
  const LoadError({
    super.key,
    required this.onRetry,
    this.message = 'Мэдээлэл ачаалж чадсангүй',
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Iconsax.wifi_square, color: C.muted, size: 40.sp),
        SizedBox(height: 12.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 13.sp),
        ),
        SizedBox(height: 14.h),
        OutlineBtn('Дахин оролдох', onPressed: onRetry),
      ],
    ),
  );
}
