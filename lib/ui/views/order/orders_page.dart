import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/order/orders_ctrl.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/order/active_order_card.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/segment_tabs.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class OrdersPage extends GetView<OrdersController> {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Миний захиалга'),
    body: GetBuilder<OrdersController>(
      builder: (_) {
        if (controller.loading) {
          return skPage([
            skBox(double.infinity, 64.h, r: 20.r),
            SizedBox(height: 16.h),
            const OrderCardsSkeleton(),
          ]);
        }
        final items = controller.items;
        return RefreshIndicator(
          color: C.orange,
          backgroundColor: C.card,
          onRefresh: controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
            children: [
              SegmentTabs(
                labels: const ['Идэвхтэй', 'Дууссан'],
                selected: controller.done ? 1 : 0,
                onChanged: (i) => controller.setDone(i == 1),
              ),
              SizedBox(height: 16.h),
              if (items.isEmpty && controller.failed)
                LoadError(
                  onRetry: controller.load,
                  message: 'Захиалга ачаалж чадсангүй',
                )
              else if (items.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 60.h),
                  child: Center(
                    child: Text(
                      'Захиалга алга',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.muted, fontSize: 13.sp),
                    ),
                  ),
                ),
              for (final o in items) ...[
                ActiveOrderCard(order: o),
                SizedBox(height: 14.h),
              ],
            ],
          ),
        );
      },
    ),
  );
}
