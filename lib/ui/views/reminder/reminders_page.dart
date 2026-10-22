import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/reminder/reminders_ctrl.dart';
import 'package:car_health/core/models/reminder/reminder_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/dashed_button.dart';
import 'package:car_health/ui/views/reminder/add_reminder_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Машины сануулга: тос, даатгал, татвар, техник үзлэг гэх мэт хугацааг хянана.
class RemindersPage extends GetView<RemindersController> {
  const RemindersPage({super.key});

  void _add() => Get.bottomSheet(
    AddReminderSheet(controller),
    isScrollControlled: true,
    backgroundColor: C.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Сануулга', eyebrow: 'Профайл'),
    body: GetBuilder<RemindersController>(
      builder: (_) => ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          if (!controller.loading && controller.items.isEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: 20.h, top: 20.h),
              child: Column(
                children: [
                  Icon(Iconsax.calendar_1, color: C.orange, size: 40.sp),
                  SizedBox(height: 12.h),
                  Text(
                    'Сануулга алга',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Тос солих, даатгал, татвар, техник үзлэгийн хугацаагаа нэмээд мартахгүй байгаарай.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: C.muted,
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          for (final r in controller.items) ...[
            _card(r),
            SizedBox(height: 12.h),
          ],
          SizedBox(height: 6.h),
          DashedButton(label: 'Сануулга нэмэх', onTap: _add),
        ],
      ),
    ),
  );

  Widget _card(Reminder r) {
    final (label, color) = r.overdue
        ? ('${-r.daysLeft} хоног хэтэрсэн', const Color(0xFFFF5C5C))
        : r.daysLeft == 0
        ? ('Өнөөдөр', C.orange)
        : r.soon
        ? ('${r.daysLeft} хоног үлдсэн', C.orange)
        : ('${r.daysLeft} хоног үлдсэн', C.muted);
    return AppCard(
      borderColor: r.overdue ? color : C.border,
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(Iconsax.calendar_1, color: color, size: 22.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  [formatDate(r.due), if (r.car.isNotEmpty) r.car].join(' · '),
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => controller.remove(r),
            icon: Icon(Iconsax.trash, color: C.muted, size: 20.sp),
          ),
        ],
      ),
    );
  }
}
