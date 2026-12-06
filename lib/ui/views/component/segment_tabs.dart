import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SegmentTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Таб бүрийн өмнөх дүрс (заавал биш, [labels]-тай ижил урттай).
  final List<IconData>? icons;
  const SegmentTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.icons,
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
            child: Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  height: tapSize(46.h),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: i == selected ? C.brandGradient : null,
                    borderRadius: BorderRadius.circular(15.r),
                    boxShadow: i == selected ? C.brandGlow : null,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icons != null) ...[
                        Icon(
                          icons![i],
                          size: 18.sp,
                          color: i == selected ? C.onBrand : C.muted,
                        ),
                        SizedBox(width: 8.w),
                      ],
                      Flexible(
                        child: Text(
                          t,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: i == selected ? C.onBrand : C.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
