import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
// import 'package:car_health/core/controllers/profile/profile_ctrl.dart'; // TODO(top-up)
// import 'package:car_health/ui/views/profile/top_up_sheet.dart'; // TODO(top-up)
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class WalletCard extends StatelessWidget {
  final AppController app;
  const WalletCard(this.app, {super.key});

  /// Хэтэвчний карт: профайл, дансны үлдэгдэл, цэнэглэх, бонус оноо.
  @override
  Widget build(BuildContext context) {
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
            Padding(padding: EdgeInsets.all(18.r), child: _content(initial)),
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

  Widget _content(String initial) => Column(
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
          // TODO(top-up): Данс цэнэглэх түр хаагдсан (backend үлдэгдэлгүй).
          // Expanded(
          //   child: GestureDetector(
          //     onTap: () => Get.bottomSheet(
          //       TopUpSheet(Get.find<ProfileController>()),
          //       isScrollControlled: true,
          //       backgroundColor: C.card,
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.vertical(
          //           top: Radius.circular(24.r),
          //         ),
          //       ),
          //     ),
          //     child: Container(
          //       height: 52.h,
          //       alignment: Alignment.center,
          //       decoration: BoxDecoration(
          //         gradient: C.brandGradient,
          //         borderRadius: BorderRadius.circular(16.r),
          //         boxShadow: C.brandGlow,
          //       ),
          //       child: Text(
          //         '+ Цэнэглэх',
          //         style: TextStyle(
          //           fontSize: 13.sp,
          //           fontWeight: FontWeight.w800,
          //           color: Colors.black,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          // SizedBox(width: 10.w),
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
                  // Бонусын дэлгэрэнгүй хуудас хараахан байхгүй тул сум харуулахгүй.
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
