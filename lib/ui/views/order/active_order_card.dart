import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';

class ActiveOrderCard extends StatelessWidget {
  final Order order;
  const ActiveOrderCard({super.key, required this.order});

  static const _steps = [
    'Төлбөр төлөгдсөн',
    'Дэлгүүр бэлтгэж байна',
    'Хүргэлтэнд гарсан',
    'Хүлээн авсан',
  ];

  Future<void> _call() async {
    if (order.shopPhone.isEmpty) {
      Get.snackbar('Холбогдох', 'Дэлгүүрийн утасны дугаар олдсонгүй');
      return;
    }
    await launchUrl(Uri(scheme: 'tel', path: order.shopPhone));
  }

  String _when(DateTime? t) => t == null
      ? ''
      : '${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final o = order;
    final current = o.step;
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
            style: const TextStyle(color: C.muted),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Divider(height: 1, color: C.border),
          ),
          if (o.cancelled)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Text(
                'Захиалга цуцлагдсан',
                style: TextStyle(
                  color: const Color(0xFFFF5C5C),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final (i, s) in _steps.indexed)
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
                          if (i < _steps.length - 1)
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
                                style: const TextStyle(color: C.muted),
                              )
                            else if (i == 1 && o.shop.isNotEmpty)
                              Text(
                                o.shop,
                                style: const TextStyle(color: C.muted),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          SizedBox(height: 4.h),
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
        ? Icon(Iconsax.tick_circle, size: 17.sp, color: Colors.black)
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
