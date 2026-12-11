import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Chip2 extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Сонгогдоогүй үеийн дүрсний өнгө (анхдагч нь текстийн өнгө).
  final Color? iconColor;
  const Chip2(
    this.label, {
    super.key,
    this.selected = false,
    this.onTap,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        // Дарах талбай хамгийн багадаа [minTapSize].
        constraints: const BoxConstraints(minHeight: minTapSize),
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
              Icon(
                icon,
                size: 16.sp,
                color: selected ? C.orange : (iconColor ?? C.text),
              ),
              SizedBox(width: 8.w),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  color: selected ? C.orange : C.text,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
