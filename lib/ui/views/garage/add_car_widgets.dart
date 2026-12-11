import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/garage/add_car_ctrl.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Жагсаалтаас сонгох алхмууд (Үйлдвэрлэгч → Загвар → Үе → Он).
class CatalogStepper extends StatelessWidget {
  final AddCarController c;
  const CatalogStepper(this.c, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: C.border),
    ),
    child: Row(
      children: [
        for (var i = 0; i < AddCarController.stepTitles.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => c.goStep(i),
              child: Column(
                children: [
                  _stepDot(i),
                  SizedBox(height: 8.h),
                  Text(
                    AddCarController.stepTitles[i],
                    style: TextStyle(color: C.muted, fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    i < c.step ? (c.stepValue(i) ?? '—') : '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: i < c.step ? C.text : C.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _stepDot(int i) {
    final done = i < c.step;
    final current = i == c.step;
    return Container(
      width: 28.r,
      height: 28.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? C.orange : Colors.transparent,
        border: Border.all(
          color: done || current ? C.orange : C.muted,
          width: 2,
        ),
      ),
      child: done
          ? Icon(Iconsax.tick_circle, size: 16.sp, color: C.onBrand)
          : Text(
              '${i + 1}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: current ? C.orange : C.muted,
              ),
            ),
    );
  }
}

/// Нэг сонголттой мөр (radio).
class RadioRow extends StatelessWidget {
  final String title;
  final String? sub;
  final bool on;
  final VoidCallback onTap;
  const RadioRow(this.title, this.sub, this.on, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Semantics(
      checked: on,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
          decoration: BoxDecoration(
            color: on ? C.orangeDark : C.card,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: on ? C.orange : C.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (sub != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        sub!,
                        style: TextStyle(color: C.muted, fontSize: 13.sp),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 26.r,
                height: 26.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? C.orange : C.muted, width: 2),
                ),
                child: on
                    ? Container(
                        width: 12.r,
                        height: 12.r,
                        decoration: const BoxDecoration(
                          color: C.orange,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
