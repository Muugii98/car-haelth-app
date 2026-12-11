import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/notifications_ctrl.dart';
import 'package:car_health/core/models/notification_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class NotificationsPage extends GetView<NotificationsController> {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Мэдэгдэл', eyebrow: 'Профайл'),
    body: GetBuilder<NotificationsController>(
      builder: (_) {
        if (controller.loading) {
          return skPage([const NotificationListSkeleton()]);
        }
        return RefreshIndicator(
          color: C.orange,
          backgroundColor: C.card,
          onRefresh: controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20.r),
            children: [
              if (controller.unread > 0)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: controller.markAllRead,
                    style: TextButton.styleFrom(
                      foregroundColor: C.orange,
                      minimumSize: const Size(minTapSize, minTapSize),
                    ),
                    child: Text(
                      'Бүгдийг уншсан болгох',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              SizedBox(height: 12.h),
              if (controller.items.isEmpty && controller.failed)
                LoadError(
                  onRetry: controller.load,
                  message: 'Мэдэгдэл ачаалж чадсангүй',
                )
              else if (controller.items.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 50.h),
                  child: Center(
                    child: Text(
                      'Мэдэгдэл алга',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.muted, fontSize: 13.sp),
                    ),
                  ),
                ),
              for (final n in controller.items) ...[
                _card(n),
                SizedBox(height: 12.h),
              ],
            ],
          ),
        );
      },
    ),
  );

  Widget _card(AppNotification n) => AppCard(
    onTap: () => controller.open(n),
    borderColor: n.read ? C.border : C.orange,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42.r,
          height: 42.r,
          decoration: const BoxDecoration(
            color: C.orangeDark,
            shape: BoxShape.circle,
          ),
          child: Icon(n.icon, color: C.orange, size: 20.sp),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      n.title,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (!n.read)
                    Container(
                      width: 9.r,
                      height: 9.r,
                      decoration: const BoxDecoration(
                        color: C.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                n.body,
                style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.4),
              ),
              SizedBox(height: 6.h),
              Text(
                n.age,
                style: TextStyle(color: C.muted, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
