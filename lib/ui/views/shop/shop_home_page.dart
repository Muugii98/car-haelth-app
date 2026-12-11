import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/models/request/sent_offer_model.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/launch.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/ui/views/shop/offer_sheet.dart';
import 'package:car_health/ui/views/shop/shop_order_transfer_info.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/count_tab.dart';
import 'package:car_health/ui/views/component/load_error.dart';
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              _notificationBell(),
            ],
          ),
          SizedBox(height: 18.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _stat('${controller.list.length}', 'Шинэ хүсэлт', true),
                SizedBox(width: 12.w),
                _stat('${controller.activeOrders}', 'Захиалга', false),
                SizedBox(width: 12.w),
                // Үнэлгээ backend-ээс ирдэггүй тул бодит тоо харуулна.
                _stat('${controller.sent.length}', 'Илгээсэн санал', false),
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
                Expanded(
                  child: CountTab(
                    label: t.$1,
                    count: t.$2,
                    on: controller.tab == i,
                    onTap: () => controller.setTab(i),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 16.h),
          if (controller.loading)
            const ShopCardsSkeleton()
          else if (controller.tab == ShopDashboardController.ordersTab &&
              controller.orders.isNotEmpty) ...[
            _ordersSummary(),
            SizedBox(height: 14.h),
            for (final o in controller.orders) ...[
              _orderCard(o),
              SizedBox(height: 14.h),
            ],
          ] else if (controller.tab == 1 && controller.sent.isNotEmpty)
            for (final o in controller.sent) ...[
              _sentCard(o),
              SizedBox(height: 14.h),
            ]
          else if ((controller.tab != 0 || controller.list.isEmpty) &&
              controller.failed)
            LoadError(onRetry: controller.retry, message: 'Ачаалж чадсангүй')
          else if (controller.tab != 0 || controller.list.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 50.h),
              child: Center(
                child: Text(
                  'Одоогоор алга',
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

  /// Нүүр дээрх мэдэгдлийн хонх: уншаагүй мэдэгдлийн тоотой.
  Widget _notificationBell() => Semantics(
    button: true,
    label: controller.unread > 0
        ? 'Мэдэгдэл, ${controller.unread} уншаагүй'
        : 'Мэдэгдэл',
    child: GestureDetector(
      onTap: controller.openNotifications,
      child: Container(
        width: 46.r,
        height: 46.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: C.border),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Iconsax.notification, color: C.text, size: 22.sp),
            if (controller.unread > 0)
              Positioned(
                top: 4.h,
                right: 4.w,
                child: Container(
                  constraints: BoxConstraints(minWidth: 17.r, minHeight: 17.r),
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: C.orange,
                    borderRadius: BorderRadius.circular(9.r),
                    border: Border.all(color: C.bg, width: 1.5),
                  ),
                  child: Text(
                    controller.unread > 9 ? '9+' : '${controller.unread}',
                    style: TextStyle(
                      color: C.onBrand,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  /// Захиалгын табын дээд нэгтгэл: шалгах ёстой төлбөр, идэвхтэй захиалга/дүн.
  Widget _ordersSummary() {
    final check = controller.needsCheck;
    return AppCard(
      borderColor: check > 0 ? C.orange : C.border,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _metric(
                  '$check',
                  'Шалгах шаардлагатай',
                  accent: check > 0,
                ),
              ),
              _metricDivider(),
              Expanded(
                child: _metric('${controller.activeOrders}', 'Идэвхтэй'),
              ),
              _metricDivider(),
              Expanded(
                child: _metric(
                  money(controller.activeAmount, zero: '0₮'),
                  'Идэвхтэй дүн',
                ),
              ),
            ],
          ),
          if (check > 0) ...[
            SizedBox(height: 10.h),
            Text(
              'Төлбөр шалгах захиалга байна — "Хүлээн авлаа" эсвэл '
              '"Мөнгө ороогүй" сонгоно уу.',
              style: TextStyle(color: C.orange, fontSize: 11.sp, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metric(String v, String k, {bool accent = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          v,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w800,
            color: accent ? C.orange : C.text,
          ),
        ),
      ),
      SizedBox(height: 2.h),
      Text(
        k,
        maxLines: 2,
        style: TextStyle(color: C.muted, fontSize: 11.sp, height: 1.2),
      ),
    ],
  );

  Widget _metricDivider() => Container(
    width: 1,
    height: 34.h,
    margin: EdgeInsets.symmetric(horizontal: 10.w),
    color: C.border,
  );

  Widget _orderCard(ShopOrder o) {
    final done = o.isDone;
    return AppCard(
      padding: EdgeInsets.all(18.r),
      borderColor: o.needsAction ? C.orange : C.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: o.car.isNotEmpty
                      ? Tag(o.car, accent: true)
                      : const SizedBox.shrink(),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                o.age,
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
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
          if (o.isTransfer) ...[
            SizedBox(height: 14.h),
            ShopOrderTransferInfo(o),
          ],
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tag(o.statusLabel, accent: !done),
                ),
              ),
              SizedBox(width: 12.w),
              if (!o.canConfirmPaid && o.nextLabel != null)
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
          if (o.canConfirmPaid) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlineBtn(
                    'Мөнгө ороогүй',
                    onPressed: () => _notReceived(o),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: PrimaryButton(
                      'Хүлээн авлаа',
                      height: 40.h,
                      onPressed: () => controller.confirmPaid(o),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Дэлгүүр данснаас мөнгө олдоогүй үед шалгах заавар, хэрэглэгчтэй холбох.
  Future<void> _notReceived(ShopOrder o) async {
    final hasPhone = o.phone.isNotEmpty;
    final go = await confirmDialog(
      title: 'Мөнгө ороогүй юу?',
      message:
          'Дансаа дахин шалгана уу'
          '${o.referenceCode.isEmpty ? '' : ' (гүйлгээний утга: ${o.referenceCode})'}. '
          'Мөнгө ороогүй бол захиалга 48 цагийн дараа автоматаар маргаантай '
          'болж, хэрэглэгчид мэдэгдэнэ.'
          '${hasPhone ? ' Хэрэглэгчтэй холбогдож болно.' : ''}',
      confirmLabel: hasPhone ? 'Хэрэглэгч рүү залгах' : 'Ойлголоо',
      cancelLabel: 'Хаах',
    );
    if (go && hasPhone) await callPhone(o.phone);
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
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tag(o.request.car, accent: true),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              o.request.age,
              style: TextStyle(color: C.muted, fontSize: 13.sp),
            ),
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
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tag(r.car, accent: true),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              r.age,
              style: TextStyle(color: C.muted, fontSize: 13.sp),
            ),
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
