import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/models/request/sent_offer_model.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/ui/views/shop/offer_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopHomePage extends GetView<ShopDashboardController> {
  const ShopHomePage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<ShopDashboardController>(
    builder: (_) => RefreshIndicator(
      color: C.orange,
      backgroundColor: C.card,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Text(
            appController.isRepair
                ? 'ЗАСВАРЫН ГАЗРЫН САМБАР'
                : 'ДЭЛГҮҮРИЙН САМБАР',
            style: TextStyle(
              color: C.orange,
              fontSize: 11.sp,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(appController.shopName, style: titleStyle),
          SizedBox(height: 18.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _stat('${controller.list.length}', 'Шинэ хүсэлт', true),
                SizedBox(width: 12.w),
                _stat('${controller.activeOrders}', 'Захиалга', false),
                SizedBox(width: 12.w),
                _stat('4.8', 'Үнэлгээ', false),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          // Гурван таб нэг мөрөнд тэнцүү хуваагдан багтана.
          Row(
            children: [
              for (final (i, t) in [
                ('Шинэ', controller.list.length),
                ('Санал илгээсэн', controller.sent.length),
                ('Захиалга', controller.orders.length),
              ].indexed) ...[
                if (i > 0) SizedBox(width: 8.w),
                Expanded(child: _tab(t.$1, t.$2, controller.tab == i, i)),
              ],
            ],
          ),
          SizedBox(height: 16.h),
          if (controller.loading)
            const ShopCardsSkeleton()
          else if (controller.tab == 2 && controller.orders.isNotEmpty)
            for (final o in controller.orders) ...[
              _orderCard(o),
              SizedBox(height: 14.h),
            ]
          else if (controller.tab == 1 && controller.sent.isNotEmpty)
            for (final o in controller.sent) ...[
              _sentCard(o),
              SizedBox(height: 14.h),
            ]
          else if (controller.tab != 0 || controller.list.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 50.h),
              child: Center(
                child: Text(
                  controller.failed
                      ? 'Ачаалж чадсангүй. Доош татаж дахин оролдоно уу'
                      : 'Одоогоор алга',
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
              ),
            )
          else
            for (final r in controller.list) ...[
              _requestCard(r),
              SizedBox(height: 14.h),
            ],
        ],
      ),
    ),
  );

  Widget _orderCard(ShopOrder o) {
    final done = o.isDone;
    return AppCard(
      padding: EdgeInsets.all(18.r),
      borderColor: o.status == 'paid' ? C.orange : C.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (o.car.isNotEmpty) Tag(o.car, accent: true),
              const Spacer(),
              Text(o.age, style: const TextStyle(color: C.muted)),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  o.title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                money(o.amount),
                style: TextStyle(
                  color: C.orange,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '${o.no} · ${o.customer}',
            style: TextStyle(color: C.muted, fontSize: 12.sp),
          ),
          SizedBox(height: 12.h),
          _info(
            o.delivery ? Iconsax.truck_fast : Iconsax.shop,
            o.delivery
                ? (o.address.isNotEmpty
                      ? o.address
                      : 'Хүргэлт · хаяг заагаагүй')
                : 'Хэрэглэгч очиж авна',
          ),
          if (o.phone.isNotEmpty) ...[
            SizedBox(height: 6.h),
            _info(Iconsax.call, o.phone),
          ],
          SizedBox(height: 14.h),
          Row(
            children: [
              Tag(o.statusLabel, accent: !done),
              const Spacer(),
              if (o.nextLabel != null)
                SizedBox(
                  height: 40.h,
                  child: PrimaryButton(
                    o.nextLabel!,
                    height: 40.h,
                    onPressed: () => controller.advanceOrder(o),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: C.muted, size: 15.sp),
      SizedBox(width: 8.w),
      Expanded(
        child: Text(
          text,
          style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.35),
        ),
      ),
    ],
  );

  Widget _sentCard(SentOffer o) => AppCard(
    padding: EdgeInsets.all(18.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Tag(o.request.car, accent: true),
            const Spacer(),
            Text(o.request.age, style: const TextStyle(color: C.muted)),
          ],
        ),
        SizedBox(height: 14.h),
        Text(
          o.request.title,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Text(
              money(o.price),
              style: TextStyle(
                color: C.orange,
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Tag(o.statusLabel),
          ],
        ),
      ],
    ),
  );

  Widget _requestCard(ShopRequest r) => AppCard(
    padding: EdgeInsets.all(18.r),
    onTap: () => Get.toNamed('/shop-request', arguments: r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Tag(r.car, accent: true),
            const Spacer(),
            Text(r.age, style: const TextStyle(color: C.muted)),
          ],
        ),
        SizedBox(height: 14.h),
        Text(
          r.title,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 6.h),
        Text(
          'Төлөв: ${r.status}',
          style: TextStyle(color: C.muted, fontSize: 13.sp),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                'Санал илгээх',
                height: 42.h,
                onPressed: () => OfferSheet.show(controller, r),
              ),
            ),
            SizedBox(width: 10.w),
            OutlineBtn('Алгасах', onPressed: () => controller.skip(r)),
          ],
        ),
      ],
    ),
  );

  Widget _tab(String label, int count, bool on, int i) => GestureDetector(
    onTap: () => controller.setTab(i),
    child: Container(
      height: 44.h,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: on ? C.orangeDark : C.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: on ? C.orange : C.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: on ? C.orange : C.text,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              constraints: BoxConstraints(minWidth: 20.r),
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: on ? C.orange : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: on ? Colors.black : C.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _stat(String v, String k, bool accent) => Expanded(
    child: AppCard(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            v,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: accent ? C.orange : C.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            k,
            style: TextStyle(color: C.muted, fontSize: 12.sp),
          ),
        ],
      ),
    ),
  );
}
