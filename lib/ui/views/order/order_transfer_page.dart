import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/order/order_transfer_ctrl.dart';
import 'package:car_health/core/models/order/order_detail_model.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/models/order/payment_flow.dart';
import 'package:car_health/core/utils/launch.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/order/review_sheet.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/dashed_button.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/info_row.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_remove_button.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/offer/offer_detail_widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Дэлгүүрийн данс руу шууд шилжүүлэх: дэлгүүрийн мэдээлэл, банкны данс,
/// гүйлгээний утга ("Хуулах" товчтой), "Төлбөр хийлээ" / "Бараагаа авлаа".
/// Arguments: [OrderDetail] эсвэл захиалгын id.
class OrderTransferPage extends GetView<OrderTransferController> {
  const OrderTransferPage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<OrderTransferController>(
    builder: (_) {
      final o = controller.order;
      return Scaffold(
        appBar: BackHeader(
          'Төлбөр шилжүүлэх',
          eyebrow: o == null ? 'Захиалга' : 'Захиалга ${o.no}',
        ),
        body: controller.loading
            ? skPage([
                skBox(double.infinity, 90.h, r: 20.r),
                SizedBox(height: 16.h),
                skBox(double.infinity, 220.h, r: 20.r),
                SizedBox(height: 16.h),
                skBox(double.infinity, 120.h, r: 20.r),
              ])
            : o == null
            ? LoadError(
                onRetry: controller.load,
                message: 'Захиалга ачаалж чадсангүй',
              )
            : RefreshIndicator(
                color: C.orange,
                backgroundColor: C.card,
                onRefresh: controller.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  children: [
                    _orderSummary(o),
                    SizedBox(height: 20.h),
                    _status(o),
                    if (o.review != null) ...[
                      _title('Таны үнэлгээ'),
                      _myReview(o.review!),
                    ],
                    // Хэнд мөнгө шилжүүлж байгаагаа эхэлж харна (итгэл):
                    // дэлгүүр → түүний данс → баримт → байршил.
                    _title('Дэлгүүр'),
                    _shop(o),
                    _title('Шилжүүлэх данс'),
                    _bank(o),
                    if (o.canUpdateReceipt || o.receiptUrl.isNotEmpty) ...[
                      _title(
                        o.canMarkPaid
                            ? 'Гүйлгээний зураг (заавал)'
                            : 'Гүйлгээний зураг',
                      ),
                      _receipt(o),
                    ],
                    _title('Байршил'),
                    ShopLocationCard(
                      name: o.shop,
                      address: o.shopAddress,
                      lat: o.shopLat,
                      lng: o.shopLng,
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: o == null ? null : _action(o),
      );
    },
  );

  /// Юунд төлж байгаа вэ: захиалгын нэр, дугаар, дүн (дэлгүүр/данснаас өмнө).
  Widget _orderSummary(OrderDetail o) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                o.title.isEmpty ? 'Сэлбэгийн захиалга' : o.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
              ),
            ),
            SizedBox(width: 12.w),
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
        SizedBox(height: 6.h),
        Text(
          'Захиалга ${o.no}',
          style: TextStyle(color: C.muted, fontSize: 12.sp),
        ),
        if (o.address.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.truck_fast, color: C.muted, size: 15.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  o.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 12.sp,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _title(String t) => Padding(
    padding: EdgeInsets.only(top: 24.h, bottom: 12.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
    ),
  );

  /// Одоогийн төлөв ба хэрэглэгчээс юу хүлээж байгааг тайлбарлана.
  Widget _status(OrderDetail o) {
    final disputed = o.status == OrderStatus.disputed;
    final done = o.status == OrderStatus.completed;
    final hint = PaymentFlow.userHint(o) ?? '';
    final color = disputed
        ? C.danger
        : done
        ? C.success
        : C.orange;
    final at = switch (o.status) {
      OrderStatus.paidByUser || OrderStatus.disputed => o.paidAt,
      OrderStatus.confirmedPaid => o.confirmedAt,
      OrderStatus.shipped => null,
      OrderStatus.completed => o.completedAt,
      _ => o.createdAt,
    };
    return AppCard(
      borderColor: color.withValues(alpha: .6),
      padding: EdgeInsets.all(18.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                disputed
                    ? Iconsax.warning_2
                    : done
                    ? Iconsax.tick_circle
                    : Iconsax.clock,
                color: color,
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  o.statusLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (at != null)
                Text(
                  formatShortDateTime(at),
                  style: TextStyle(color: C.muted, fontSize: 11.sp),
                ),
            ],
          ),
          if (hint.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              hint,
              style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.5),
            ),
          ],
          SizedBox(height: 14.h),
          _progress(o.step),
          SizedBox(height: 8.h),
          Text(
            'Алхам ${o.step}/4 · ${PaymentFlow.currentLabel(o.status)}',
            style: TextStyle(
              color: C.muted,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// 4 алхмын зураас: баталгаажсан → шилжүүлсэн → дэлгүүр хүлээн авсан → бараа авсан.
  Widget _progress(int step) => Row(
    children: [
      for (var i = 0; i < 4; i++) ...[
        if (i > 0) SizedBox(width: 6.w),
        Expanded(
          child: Container(
            height: 4.h,
            decoration: BoxDecoration(
              color: i < step ? C.orange : C.border,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
        ),
      ],
    ],
  );

  /// Банк, данс, эзэмшигч, дүн, гүйлгээний утга — хуулах товчтой.
  Widget _bank(OrderDetail o) => AppCard(
    padding: EdgeInsets.all(18.r),
    child: Column(
      children: [
        InfoRow(Iconsax.bank, 'Банк', o.bankName.isEmpty ? '—' : o.bankName),
        const InfoDivider(),
        _copyRow(Iconsax.card, 'Дансны дугаар', o.bankAccount, 'Дансны дугаар'),
        const InfoDivider(),
        InfoRow(
          Iconsax.user,
          'Эзэмшигч',
          o.bankAccountName.isEmpty ? '—' : o.bankAccountName,
        ),
        const InfoDivider(),
        _copyRow(
          Iconsax.money_4,
          'Дүн',
          money(o.amount),
          'Дүн',
          copyText: '${o.amount}',
        ),
        const InfoDivider(),
        _copyRow(
          Iconsax.receipt_text,
          'Гүйлгээний утга',
          o.referenceCode,
          'Гүйлгээний утга',
          accent: true,
        ),
      ],
    ),
  );

  Widget _copyRow(
    IconData icon,
    String label,
    String value,
    String copyLabel, {
    String? copyText,
    bool accent = false,
  }) => Row(
    children: [
      Icon(icon, color: C.orange, size: 20.sp),
      SizedBox(width: 12.w),
      Text(
        label,
        style: TextStyle(color: C.muted, fontSize: 13.sp),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Text(
          value.isEmpty ? '—' : value,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: accent ? C.orange : C.text,
            fontSize: 13.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (value.isNotEmpty)
        Semantics(
          button: true,
          label: '$copyLabel хуулах',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => controller.copy(copyText ?? value, copyLabel),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: minTapSize),
              child: Padding(
                padding: EdgeInsets.only(left: 10.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.copy, color: C.orange, size: 16.sp),
                    SizedBox(width: 4.w),
                    Text(
                      'Хуулах',
                      style: TextStyle(
                        color: C.orange,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );

  /// Сонгосон (local) эсвэл илгээсэн (сервер) гүйлгээний зураг, эсвэл нэмэх товч.
  Widget _receipt(OrderDetail o) {
    final path =
        controller.receiptPath ?? (o.receiptUrl.isEmpty ? null : o.receiptUrl);
    if (path == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashedButton(
            label: 'Зураг хавсаргах',
            onTap: o.canMarkPaid ? _chooseSource : _replaceReceipt,
          ),
          // Backend зураггүй мэдэгдлийг хүлээж авдаггүй: юу хийхийг хэлнэ.
          if (o.canMarkPaid) ...[
            SizedBox(height: 8.h),
            Text(
              'Төлбөр хийхийн тулд гүйлгээний зургаа хавсаргана уу.',
              style: TextStyle(color: C.muted, fontSize: 12.sp),
            ),
          ],
        ],
      );
    }
    return Stack(
      children: [
        GestureDetector(
          onTap: () => PhotoViewerPage.open([path], 0),
          child: Container(
            height: 180.h,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: C.card,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: C.border),
            ),
            child: PhotoImage(path, height: 180.h),
          ),
        ),
        if (controller.receiptPath != null)
          Positioned(
            top: 0,
            right: 0,
            child: PhotoRemoveButton(onTap: controller.removeReceipt),
          )
        else if (o.canUpdateReceipt && !o.canMarkPaid)
          Positioned(bottom: 10.h, right: 10.w, child: _replaceChip()),
      ],
    );
  }

  /// Баримт харагдаж байхад "Солих" товч (paid_by_user/disputed үед).
  Widget _replaceChip() => Material(
    color: C.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.r),
      side: const BorderSide(color: C.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: _replaceReceipt,
      child: Semantics(
        button: true,
        label: 'Гүйлгээний зураг солих',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.camera, color: C.orange, size: 16.sp),
              SizedBox(width: 6.w),
              Text(
                'Солих',
                style: TextStyle(
                  color: C.orange,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  void _chooseSource() => showImageSourceSheet(
    title: 'Гүйлгээний зураг',
    onPick: controller.pickReceipt,
  );

  void _replaceReceipt() => showImageSourceSheet(
    title: 'Гүйлгээний зураг',
    onPick: controller.replaceReceipt,
  );

  Widget _shop(OrderDetail o) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Row(
      children: [
        ShopLogo(o.shopLogo, size: 56.r),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.shop,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 5.h),
              // Үнэлгээ · борлуулалт: хэнд мөнгө шилжүүлж байгаагаа үнэлэхэд тусална.
              Row(
                children: [
                  Icon(
                    o.shopRating > 0 ? Iconsax.star1 : Iconsax.star,
                    color: C.orange,
                    size: 15.sp,
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: Text(
                      [
                        o.shopRating > 0
                            ? '${o.shopRating.toStringAsFixed(1)} (${o.shopRatingCount})'
                            : 'Үнэлгээгүй',
                        o.shopSalesCount > 0
                            ? '${o.shopSalesCount} борлуулалт'
                            : 'Шинэ дэлгүүр',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
              if (o.shopPhone.isNotEmpty) ...[
                SizedBox(height: 3.h),
                Text(
                  o.shopPhone,
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
              ],
            ],
          ),
        ),
        if (o.shopPhone.isNotEmpty)
          Material(
            color: C.orange.withValues(alpha: .14),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => callPhone(o.shopPhone),
              child: Semantics(
                button: true,
                label: 'Дэлгүүр рүү залгах',
                child: SizedBox(
                  width: 46.r,
                  height: 46.r,
                  child: Icon(Iconsax.call, color: C.orange, size: 22.sp),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  /// Төлвөөс хамаарах үндсэн үйлдэл. Үйлдэлгүй төлөвт товч харагдахгүй.
  Widget? _action(OrderDetail o) {
    if (o.canMarkPaid) {
      return BottomActionBar(
        bordered: true,
        child: PrimaryButton('Төлбөр хийлээ', onPressed: controller.markPaid),
      );
    }
    if (o.canComplete) {
      return BottomActionBar(
        bordered: true,
        child: PrimaryButton('Бараагаа авлаа', onPressed: _complete),
      );
    }
    if (o.canReview) {
      return BottomActionBar(
        bordered: true,
        child: PrimaryButton('Үнэлгээ өгөх', onPressed: _review),
      );
    }
    return null;
  }

  /// Бараагаа авсны дараа шууд үнэлгээ асууна.
  Future<void> _complete() async {
    if (await controller.complete()) await _review();
  }

  Future<void> _review() async {
    final o = controller.order;
    if (o == null || !o.canReview) return;
    await ReviewSheet.show(shop: o.shop, onSubmit: controller.review);
  }

  /// Хэрэглэгчийн өгсөн үнэлгээ, сэтгэгдэл.
  Widget _myReview(OrderReview r) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StarRating(rating: r.rating, size: 18),
            SizedBox(width: 8.w),
            Text(
              ReviewSheet.labels[r.rating - 1],
              style: TextStyle(
                color: C.orange,
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (r.comment.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(r.comment, style: TextStyle(fontSize: 13.sp, height: 1.4)),
        ],
      ],
    ),
  );
}
