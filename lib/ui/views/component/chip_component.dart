import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Chip2 extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  const Chip2(
    this.label, {
    super.key,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: selected ? C.orangeDark.withValues(alpha: .4) : C.card,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: selected ? C.orange : C.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16.sp, color: selected ? C.orange : C.text),
            SizedBox(width: 8.w),
          ],
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              color: selected ? C.orange : C.text,
            ),
          ),
        ],
      ),
    ),
  );
}
