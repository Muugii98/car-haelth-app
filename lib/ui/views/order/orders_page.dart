import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/order/orders_ctrl.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/order/active_order_card.dart';
import 'package:flutter/material.dart';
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
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: C.border),
                ),
                child: Row(
                  children: [
                    _seg(
                      'Идэвхтэй',
                      !controller.done,
                      () => controller.setDone(false),
                    ),
                    _seg(
                      'Дууссан',
                      controller.done,
                      () => controller.setDone(true),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              if (items.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 60.h),
                  child: Center(
                    child: Text(
                      controller.failed
                          ? 'Захиалга ачаалж чадсангүй. Доош татаж дахин оролдоно уу'
                          : 'Захиалга алга',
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

  Widget _seg(String t, bool on, VoidCallback f) => Expanded(
    child: GestureDetector(
      onTap: f,
      child: Container(
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? C.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Text(
          t,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: on ? Colors.black : C.muted,
          ),
        ),
      ),
    ),
  );
}
