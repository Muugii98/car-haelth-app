import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/profile/profile_ctrl.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/profile/top_up_sheet.dart';

import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<AppController>(
    builder: (app) {
      final items = [
        (Iconsax.car, 'Миний гараж', controller.openGarage),
        (Iconsax.receipt_2, 'Миний захиалга', controller.openOrders),
        (Iconsax.location, 'Хүргэлтийн хаяг', () => Get.toNamed('/addresses')),
        (
          Iconsax.card,
          'Төлбөрийн хэрэгсэл',
          () => Get.toNamed('/payment-methods'),
        ),
        if (!app.isShop)
          (Iconsax.calendar_1, 'Сануулга', () => Get.toNamed('/reminders')),
        (Iconsax.notification, 'Мэдэгдэл', () => Get.toNamed('/notifications')),
        (Iconsax.message_question, 'Тусламж', () => Get.toNamed('/help')),
      ];
      return ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Text('Профайл', style: titleStyle),
          SizedBox(height: 18.h),
          _accountCard(app),
          SizedBox(height: 18.h),
          Container(
            decoration: BoxDecoration(
              color: C.card,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: C.border),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (final (i, it) in items.indexed) ...[
                    ListTile(
                      onTap: it.$3,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 6.h,
                      ),
                      leading: Icon(it.$1, color: C.orange),
                      title: Text(
                        it.$2,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: const Icon(
                        Iconsax.arrow_right_3,
                        color: C.muted,
                      ),
                    ),
                    if (i < items.length - 1)
                      const Divider(height: 1, color: C.border),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 18.h),
          AppCard(
            onTap: controller.logout,
            child: Row(
              children: [
                Icon(Iconsax.logout, color: Colors.redAccent, size: 22.sp),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    'Гарах',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (app.isTester) ...[
            SizedBox(height: 12.h),
            AppCard(
              onTap: controller.deleteAccount,
              child: Row(
                children: [
                  Icon(Iconsax.trash, color: Colors.redAccent, size: 22.sp),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'Бүртгэл устгах',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );

  /// Хэтэвчний карт: профайл, дансны үлдэгдэл, цэнэглэх, бонус оноо.
  Widget _accountCard(AppController app) {
    final initial = app.userName.isEmpty
        ? '?'
        : app.userName.characters.first.toUpperCase();
    final r = 26.r;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: const Color(0x33FD6100)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA23E00), Color(0xFF4A200A), Color(0xFF0D0D0D)],
          stops: [0, .5, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4DFD6100),
            blurRadius: 30,
            spreadRadius: -8,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Stack(
          children: [
            // Машины silhouette (watermark)
            Positioned(
              right: 8.r,
              bottom: 40.r,
              child: Icon(
                Iconsax.car,
                size: 120.sp,
                color: const Color(0x0FFFFFFF),
              ),
            ),
            // Чимэглэлийн тойргууд (карт шиг харагдуулна)
            Positioned(
              top: -60.r,
              right: -50.r,
              child: _ring(190.r, const Color(0x1FFFFFFF)),
            ),
            Positioned(
              top: -20.r,
              right: -90.r,
              child: _ring(190.r, const Color(0x14FFFFFF)),
            ),
            Positioned(
              bottom: -80.r,
              left: -60.r,
              child: Container(
                width: 200.r,
                height: 200.r,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x33FD6100), Color(0x00FD6100)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(18.r),
              child: _walletContent(app, initial),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 22.r),
    ),
  );

  Widget _walletContent(AppController app, String initial) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          GestureDetector(
            onTap: () => Get.toNamed('/edit-profile'),
            child: Container(
              width: 46.r,
              height: 46.r,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: C.brandGradient,
                borderRadius: BorderRadius.circular(15.r),
                boxShadow: C.brandGlow,
              ),
              child: app.avatarPath != null
                  ? PhotoImage(app.avatarPath!, width: 46.r, height: 46.r)
                  : Text(
                      initial,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Get.toNamed('/edit-profile'),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          app.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(Iconsax.edit_2, size: 14.sp, color: Colors.white60),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  app.isShop ? '${app.phone} · ${app.shopName}' : app.phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white60, fontSize: 12.sp),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0x14FFFFFF),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: const Color(0x66FFA24C)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.wallet_2, size: 14.sp, color: Colors.white),
                SizedBox(width: 6.w),
                Text(
                  'Хэтэвч',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      SizedBox(height: 22.h),
      Text(
        'ДАНСНЫ ҮЛДЭГДЭЛ',
        style: TextStyle(
          color: Colors.white60,
          fontSize: 11.sp,
          letterSpacing: 1,
        ),
      ),
      SizedBox(height: 6.h),
      Text(
        money(app.balance, zero: '0₮'),
        style: TextStyle(
          fontSize: 28.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: .5,
        ),
      ),
      SizedBox(height: 20.h),
      Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Get.bottomSheet(
                TopUpSheet(controller),
                isScrollControlled: true,
                backgroundColor: C.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                  ),
                ),
              ),
              child: Container(
                height: 52.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: C.brandGradient,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: C.brandGlow,
                ),
                child: Text(
                  '+ Цэнэглэх',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Container(
              height: 52.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x1FFFFFFF), Color(0x0AFFFFFF)],
                ),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0x4DFFA24C)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30.r,
                    height: 30.r,
                    decoration: const BoxDecoration(
                      color: Color(0x33FFC247),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Iconsax.star,
                      size: 16.sp,
                      color: const Color(0xFFFFC247),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Бонус',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11.sp,
                          ),
                        ),
                        Text(
                          '${groupDigits(app.bonus)} оноо',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Iconsax.arrow_right_3,
                    size: 16.sp,
                    color: Colors.white60,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      SizedBox(height: 12.h),
      Center(
        child: Text(
          'Захиалга бүрийн ${AppController.bonusPercent}% бонус оноо болж буцна',
          style: TextStyle(color: Colors.white54, fontSize: 11.sp),
        ),
      ),
    ],
  );
}
