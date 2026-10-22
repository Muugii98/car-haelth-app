import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Tag extends StatelessWidget {
  final String label;
  final bool accent;
  const Tag(this.label, {super.key, this.accent = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
    decoration: BoxDecoration(
      color: accent ? C.orangeDark : const Color(0xFF2A2A2A),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: accent ? C.orange : C.text,
      ),
    ),
  );
}
