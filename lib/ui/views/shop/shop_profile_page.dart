import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';

import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopProfilePage extends GetView<ShopDashboardController> {
  const ShopProfilePage({super.key});

  List<(IconData, String, String)> _items(AppController app) => [
    (Iconsax.shop, '${app.businessOf} мэдээлэл', '/shop-info'),
    (
      Iconsax.box,
      app.isRepair ? 'Үйлчилгээ, барааны жагсаалт' : 'Барааны жагсаалт',
      '/shop-products',
    ),
    (Iconsax.notification, 'Мэдэгдэл', '/notifications'),
    (Iconsax.message_question, 'Тусламж', '/help'),
  ];

  @override
  Widget build(BuildContext context) => GetBuilder<AppController>(
    builder: (app) {
      final shop = app.shopName;
      return ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Text('Профайл', style: titleStyle),
          SizedBox(height: 18.h),
          AppCard(
            padding: EdgeInsets.all(18.r),
            child: Row(
              children: [
                if (app.shopLogoPath != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: PhotoImage(
                      app.shopLogoPath!,
                      width: 52.r,
                      height: 52.r,
                    ),
                  )
                else
                  Container(
                    width: 52.r,
                    height: 52.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: C.brandGradient,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: C.brandGlow,
                    ),
                    child: Icon(Iconsax.shop, color: C.onBrand, size: 26.sp),
                  ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        app.shopAddress.isEmpty
                            ? '${app.displayName} · ${app.phone}'
                            : '${app.shopAddress} · ${app.phone}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: C.muted, fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
                  for (final (i, it) in _items(app).indexed) ...[
                    ListTile(
                      onTap: () => Get.toNamed(it.$3),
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
                    if (i < _items(app).length - 1)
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
                Icon(Iconsax.logout, color: C.danger, size: 22.sp),
                SizedBox(width: 14.w),
                Text(
                  'Гарах',
                  style: TextStyle(
                    color: C.danger,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
