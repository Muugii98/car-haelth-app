import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SegmentTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const SegmentTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(6.r),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: C.border),
    ),
    child: Row(
      children: [
        for (final (i, t) in labels.indexed)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                height: 46.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: i == selected ? C.brandGradient : null,
                  borderRadius: BorderRadius.circular(15.r),
                  boxShadow: i == selected ? C.brandGlow : null,
                ),
                child: Text(
                  t,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: i == selected ? Colors.black : C.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
