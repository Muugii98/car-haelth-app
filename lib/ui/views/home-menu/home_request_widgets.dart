import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/request/my_request_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Миний хүсэлтийн карт: гарчиг, хугацаа, төлөвийн шошго.
class RequestCard extends StatelessWidget {
  final MyRequest r;
  final VoidCallback onOpenOffers;
  const RequestCard(this.r, {super.key, required this.onOpenOffers});

  @override
  Widget build(BuildContext context) {
    final ordered = r.status == 'accepted';
    final closed = r.status == 'closed' || r.status == 'cancelled';
    final has = r.offers > 0 && !ordered && !closed;
    final (label, bg, fg, icon) = ordered
        ? ('Захиалга өгсөн', C.orangeDark, C.orange, Iconsax.tick_circle)
        : closed
        ? ('Хаагдсан', C.surface2, C.muted, null)
        : has
        ? ('${r.offers} санал ирлээ', C.orange, C.onBrand, null)
        : ('Хүлээгдэж байна', C.surface2, C.muted, null);
    return AppCard(
      // Захиалга өгсөн хүсэлт дээр дарвал захиалгын хуудас, бусад үед ирсэн саналууд.
      onTap: ordered ? () => Get.toNamed('/orders') : onOpenOffers,
      borderColor: ordered ? C.orange.withValues(alpha: .5) : C.border,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  r.age,
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12.r),
              border: ordered
                  ? Border.all(color: C.orange.withValues(alpha: .5))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: 16.sp),
                  SizedBox(width: 6.w),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
