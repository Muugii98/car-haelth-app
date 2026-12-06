import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Нэр + тоотой шүүлтүүрийн таб (нүүрний хүсэлтүүд, дэлгүүрийн нүүр).
class CountTab extends StatelessWidget {
  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;
  const CountTab({
    super.key,
    required this.label,
    required this.count,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    label: '$label, $count',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: tapSize(44.h),
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: on ? C.orangeDark : C.card,
          borderRadius: BorderRadius.circular(21.r),
          border: Border.all(color: on ? C.orange : C.border),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: on ? C.orange : C.text,
                ),
              ),
              SizedBox(width: 6.w),
              Container(
                constraints: BoxConstraints(minWidth: 20.r),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: on ? C.orange : C.surface2,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: on ? C.onBrand : C.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
