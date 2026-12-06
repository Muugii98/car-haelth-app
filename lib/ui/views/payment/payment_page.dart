import 'package:car_health/ui/views/component/missing_args_view.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/payment/payment_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/payment_badge.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class PaymentPage extends GetView<PaymentController> {
  const PaymentPage({super.key});

  @override
  Widget build(BuildContext context) => Get.arguments is! Offer
      ? const MissingArgsView()
      : GetBuilder<PaymentController>(
          builder: (_) {
            final o = controller.offer;
            return Scaffold(
              appBar: const BackHeader(
                'Төлбөр',
                eyebrow: 'Захиалга баталгаажуулах',
              ),
              body: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                children: [
                  _summary(o),
                  _title('Хүлээн авах'),
                  Row(
                    children: [
                      Expanded(
                        child: _delivery(
                          Iconsax.shop,
                          'Очиж авах',
                          'Дэлгүүрээс',
                          controller.pickup,
                          () => controller.setPickup(true),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _delivery(
                          Iconsax.truck_fast,
                          'Хүргүүлэх',
                          'Хаягаар',
                          !controller.pickup,
                          () => controller.setPickup(false),
                        ),
                      ),
                    ],
                  ),
                  if (controller.pickup && o.address.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Icon(Iconsax.location, color: C.muted, size: 15.sp),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            o.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: C.muted, fontSize: 12.sp),
                          ),
                        ),
                      ],
                    ),
                  ],
                  _title('Төлбөрийн хэлбэр'),
                  for (final (i, m) in PaymentController.methods.indexed) ...[
                    _method(i, m),
                    SizedBox(height: 10.h),
                  ],
                  _title('Төлбөрийн задаргаа'),
                  AppCard(
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      children: [
                        _row('Сэлбэг', money(o.price)),
                        SizedBox(height: 12.h),
                        _row(
                          'Хүргэлт',
                          controller.pickup ? 'Үнэгүй' : 'Дэлгүүртэй тохирно',
                          muted: true,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: const Divider(height: 1, color: C.border),
                        ),
                        _row(
                          'Нийт төлөх',
                          money(o.price),
                          accent: true,
                          big: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: C.card,
                  border: Border(top: BorderSide(color: C.border)),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
                    child: Row(
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Нийт',
                              style: TextStyle(color: C.muted, fontSize: 12.sp),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              money(o.price),
                              style: TextStyle(
                                color: C.orange,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: PrimaryButton(
                            'Төлөх',
                            onPressed: controller.pay,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );

  Widget _title(String t) => Padding(
    padding: EdgeInsets.only(top: 26.h, bottom: 12.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
    ),
  );

  Widget _summary(Offer o) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Row(
      children: [
        ShopLogo(o.logo, size: 64.r),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Get.find<AppController>().requestTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(Iconsax.shop, color: C.muted, size: 14.sp),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Text(
                      o.shop,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
              if (o.condition.isNotEmpty || o.warranty.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    if (o.condition.isNotEmpty) Tag(o.condition),
                    if (o.warranty.isNotEmpty) Tag(o.warranty, accent: true),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _delivery(
    IconData icon,
    String title,
    String sub,
    bool on,
    VoidCallback f,
  ) => AppCard(
    color: on ? C.orangeDark : C.card,
    borderColor: on ? C.orange : C.border,
    padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
    onTap: f,
    child: Row(
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: (on ? C.orange : C.muted).withValues(alpha: .15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: on ? C.orange : C.muted, size: 18.sp),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                sub,
                style: TextStyle(color: C.muted, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _method(int i, (String, String, String, String?, String) m) {
    final on = controller.method == i;
    return AppCard(
      color: on ? C.orangeDark : C.card,
      borderColor: on ? C.orange : C.border,
      onTap: () => controller.setMethod(i),
      child: Row(
        children: [
          PaymentBadge(m.$1, asset: m.$4, size: 46.r),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.$2,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  controller.subtitle(i),
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26.r,
            height: 26.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? C.orange : Colors.transparent,
              border: Border.all(color: on ? C.orange : C.muted, width: 2),
            ),
            child: on
                ? Icon(Icons.check_rounded, color: Colors.black, size: 16.sp)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _row(
    String k,
    String v, {
    bool accent = false,
    bool muted = false,
    bool big = false,
  }) => Row(
    children: [
      Expanded(
        child: Text(
          k,
          style: TextStyle(
            color: big ? C.text : C.muted,
            fontSize: big ? 14.sp : 13.sp,
            fontWeight: big ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
      Text(
        v,
        style: TextStyle(
          color: accent
              ? C.orange
              : muted
              ? C.muted
              : C.text,
          fontSize: big ? 17.sp : 13.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
