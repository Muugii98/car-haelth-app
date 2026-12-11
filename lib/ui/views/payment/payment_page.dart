import 'package:car_health/ui/views/component/missing_args_view.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/payment/payment_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Сонгосон саналыг баталгаажуулах: хүлээн авах хэлбэр, дүн.
/// "Баталгаажуулах" дарсны дараа дэлгүүрийн данс, гүйлгээний утга `/order-transfer`-т харагдана.
class PaymentPage extends GetView<PaymentController> {
  const PaymentPage({super.key});

  @override
  Widget build(BuildContext context) => Get.arguments is! Offer
      ? const MissingArgsView()
      : GetBuilder<PaymentController>(
          builder: (_) {
            final o = controller.offer;
            return Scaffold(
              appBar: const BackHeader('Баталгаажуулах', eyebrow: 'Захиалга'),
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
                  if (!controller.pickup) ...[
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Icon(
                          Iconsax.location,
                          color: controller.deliveryAddress == null
                              ? C.orange
                              : C.muted,
                          size: 15.sp,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            controller.deliveryAddress == null
                                ? 'Хүргэлтийн хаяг бүртгээгүй'
                                : '${controller.deliveryAddress!.title} · '
                                      '${controller.deliveryAddress!.detail}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: controller.deliveryAddress == null
                                  ? C.orange
                                  : C.muted,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _pickAddress,
                          style: TextButton.styleFrom(
                            foregroundColor: C.orange,
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            minimumSize: const Size(minTapSize, minTapSize),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            controller.deliveryAddress == null
                                ? 'Нэмэх'
                                : 'Солих',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  _title('Төлбөрийн хэлбэр'),
                  _transferInfo(),
                  _title('Төлбөрийн задаргаа'),
                  AppCard(
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      children: [
                        _row('Сэлбэгийн төлбөр', money(o.price)),
                        SizedBox(height: 12.h),
                        _row(
                          'Хүргэлт',
                          controller.pickup ? 'Үнэгүй' : 'Дэлгүүртэй тусад нь',
                          muted: true,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: const Divider(height: 1, color: C.border),
                        ),
                        _row(
                          'Одоо шилжүүлэх',
                          money(o.price),
                          accent: true,
                          big: true,
                        ),
                        if (!controller.pickup) ...[
                          SizedBox(height: 10.h),
                          Text(
                            'Хүргэлтийн төлбөрийг дэлгүүртэй тусад нь тохирч, '
                            'шууд төлнө. Энэ дүнд ороогүй.',
                            style: TextStyle(
                              color: C.muted,
                              fontSize: 11.5.sp,
                              height: 1.4,
                            ),
                          ),
                        ],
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
                              'Шилжүүлэх дүн',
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
                            'Баталгаажуулах',
                            onPressed: controller.confirm,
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

  /// Хүргэлтийн хаяг сонгох / шинээр нэмэх.
  void _pickAddress() {
    AppSheet.show(
      Builder(
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: SheetHandle()),
                SizedBox(height: 18.h),
                Text(
                  'Хүргэлтийн хаяг',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Захиалгыг аль хаяг дээр хүргэх вэ?',
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
                SizedBox(height: 16.h),
                if (controller.addresses.isEmpty)
                  Text(
                    'Одоогоор хаяг бүртгэгдээгүй байна.',
                    style: TextStyle(color: C.orange, fontSize: 13.sp),
                  ),
                for (final a in controller.addresses) ...[
                  _addressOption(a),
                  SizedBox(height: 10.h),
                ],
                SizedBox(height: 4.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlineBtn(
                    '+ Шинэ хаяг нэмэх',
                    onPressed: () {
                      popRoute();
                      controller.manageAddress();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _addressOption(Address a) {
    final on = controller.deliveryAddress?.id == a.id;
    return AppCard(
      color: on ? C.orangeDark : C.card,
      borderColor: on ? C.orange : C.border,
      onTap: () {
        controller.selectAddress(a);
        popRoute();
      },
      child: Row(
        children: [
          Icon(Iconsax.location, color: on ? C.orange : C.muted, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (a.isDefault) ...[
                      SizedBox(width: 8.w),
                      Text(
                        'Үндсэн',
                        style: TextStyle(
                          color: C.orange,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 3.h),
                Text(
                  a.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
              ],
            ),
          ),
          if (on) Icon(Iconsax.tick_circle, color: C.orange, size: 20.sp),
        ],
      ),
    );
  }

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
                controller.title,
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

  /// Дэлгүүрийн данс руу шууд шилжүүлэх тайлбар (төлбөрийн систем дамжихгүй).
  Widget _transferInfo() => AppCard(
    color: C.orangeDark,
    borderColor: C.orange,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46.r,
          height: 46.r,
          decoration: BoxDecoration(
            color: C.orange.withValues(alpha: .15),
            shape: BoxShape.circle,
          ),
          child: Icon(Iconsax.bank, color: C.orange, size: 22.sp),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Дэлгүүрийн данс руу шилжүүлэх',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4.h),
              Text(
                'Баталгаажуулсны дараа дэлгүүрийн нэр, утас, хаяг, дансны '
                'дугаар болон гүйлгээний утга харагдана.',
                style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    ),
  );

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
