import 'package:car_health/core/utils/launch.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/models/order/payment_flow.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/order/review_sheet.dart';
import 'package:car_health/core/controllers/order/orders_ctrl.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ActiveOrderCard extends StatelessWidget {
  final Order order;
  const ActiveOrderCard({super.key, required this.order});

  void _openTransfer() => Get.toNamed('/order-transfer', arguments: order.id);

  Future<void> _call() => callPhone(order.shopPhone);

  Future<void> _review() => ReviewSheet.show(
    shop: order.shop,
    onSubmit: (rating, comment) =>
        Get.find<OrdersController>().review(order.id, rating, comment),
  );

  String _when(DateTime? t) => t == null ? '' : formatShortDateTime(t);

  @override
  Widget build(BuildContext context) {
    final o = order;
    final current = o.step;
    final steps = PaymentFlow.stepsFor(transfer: o.isTransfer);
    final disputed = o.status == OrderStatus.disputed;
    return AppCard(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  o.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                money(o.amount),
                style: TextStyle(
                  color: C.orange,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            [o.no, o.shop].where((e) => e.isNotEmpty).join(' · '),
            style: TextStyle(color: C.muted, fontSize: 13.sp),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Divider(height: 1, color: C.border),
          ),
          if (o.isTransfer && o.referenceCode.isNotEmpty) ...[
            Text(
              'Гүйлгээний утга: ${o.referenceCode}',
              style: TextStyle(color: C.muted, fontSize: 12.sp),
            ),
            SizedBox(height: 12.h),
          ],
          if (disputed)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Text(
                'Төлбөр маргаантай: дэлгүүр 48 цагт баталгаажуулаагүй',
                style: TextStyle(
                  color: C.danger,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (o.cancelled)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Text(
                'Захиалга цуцлагдсан',
                style: TextStyle(
                  color: C.danger,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final (i, s) in steps.indexed)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 28.w,
                      child: Column(
                        children: [
                          _dot(
                            i < current
                                ? 2
                                : i == current
                                ? 1
                                : 0,
                          ),
                          if (i < steps.length - 1)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: i < current ? C.orange : C.border,
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 18.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: i <= current ? C.text : C.muted,
                              ),
                            ),
                            if (i == 0 && current > 0)
                              Text(
                                _when(o.createdAt),
                                style: TextStyle(
                                  color: C.muted,
                                  fontSize: 13.sp,
                                ),
                              )
                            else if (i == 1 &&
                                !o.isTransfer &&
                                o.shop.isNotEmpty)
                              Text(
                                o.shop,
                                style: TextStyle(
                                  color: C.muted,
                                  fontSize: 13.sp,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          SizedBox(height: 4.h),
          if (o.reviewRating != null) ...[
            Row(
              children: [
                Text(
                  'Таны үнэлгээ',
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
                SizedBox(width: 8.w),
                StarRating(rating: o.reviewRating!, size: 16),
              ],
            ),
            SizedBox(height: 12.h),
          ],
          if (o.canReview) ...[
            SizedBox(
              width: double.infinity,
              child: PrimaryButton('Үнэлгээ өгөх', onPressed: _review),
            ),
            SizedBox(height: 10.h),
          ] else if (o.isTransfer) ...[
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                PaymentFlow.userActionLabel(o.status),
                onPressed: _openTransfer,
              ),
            ),
            SizedBox(height: 10.h),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlineBtn('Дэлгүүртэй холбогдох', onPressed: _call),
          ),
        ],
      ),
    );
  }

  /// state: 0 = хүлээгдэж буй, 1 = одоогийн, 2 = дууссан
  Widget _dot(int state) => Container(
    width: 28.r,
    height: 28.r,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: state == 2 ? C.orange : Colors.transparent,
      border: Border.all(color: state == 0 ? C.border : C.orange, width: 2.5),
    ),
    child: state == 2
        ? Icon(Iconsax.tick_circle, size: 17.sp, color: C.onBrand)
        : state == 1
        ? Center(
            child: Container(
              width: 10.r,
              height: 10.r,
              decoration: const BoxDecoration(
                color: C.orange,
                shape: BoxShape.circle,
              ),
            ),
          )
        : null,
  );
}
