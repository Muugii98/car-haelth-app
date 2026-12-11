import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/icon_box.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class CarCard extends StatelessWidget {
  final Car car;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback onDelete;
  const CarCard({
    super.key,
    required this.car,
    required this.active,
    required this.onSelect,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    borderColor: active ? C.orange : C.border,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              IconBox(Iconsax.car, size: 48.r),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  car.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              active
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: C.orange,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Идэвхтэй',
                        style: TextStyle(
                          color: C.onBrand,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : OutlineBtn('Сонгох', onPressed: onSelect),
              IconButton(
                tooltip: 'Машин устгах',
                onPressed: onDelete,
                icon: Icon(Iconsax.trash, color: C.muted, size: 20.sp),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: C.border),
        Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              _Spec('Он', car.year),
              _Spec('Рам', car.frame),
              _Spec('Хөдөлгүүр', car.engine),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Spec extends StatelessWidget {
  final String k, v;
  const _Spec(this.k, this.v);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          k,
          style: TextStyle(color: C.muted, fontSize: 13.sp),
        ),
        SizedBox(height: 4.h),
        Text(
          v.isEmpty ? '—' : v,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
