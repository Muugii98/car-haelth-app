import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_products_ctrl.dart';
import 'package:car_health/core/models/shop/product_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/shop/add_product_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopProductsPage extends GetView<ShopProductsController> {
  const ShopProductsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Барааны жагсаалт', eyebrow: 'Дэлгүүр'),
    body: GetBuilder<ShopProductsController>(
      builder: (_) => controller.loading
          ? skPage([const ProductCardsSkeleton()])
          : RefreshIndicator(
              color: C.orange,
              backgroundColor: C.card,
              onRefresh: controller.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(20.r),
                children: [
                  if (controller.products.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 60.h),
                      child: Center(
                        child: Text(
                          controller.failed
                              ? 'Ачаалж чадсангүй. Доош татаж дахин оролдоно уу'
                              : 'Бараа нэмээгүй байна',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: C.muted, fontSize: 13.sp),
                        ),
                      ),
                    ),
                  for (final p in controller.products) ...[
                    _card(p),
                    SizedBox(height: 12.h),
                  ],
                ],
              ),
            ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
        child: PrimaryButton(
          '+ Бараа нэмэх',
          onPressed: () {
            controller.resetForm();
            Get.bottomSheet(
              AddProductSheet(controller),
              isScrollControlled: true,
              backgroundColor: C.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _card(Product p) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Row(
      children: [
        if (p.images.isNotEmpty) ...[
          GestureDetector(
            onTap: () => PhotoViewerPage.open(p.images, 0),
            child: Container(
              width: 60.r,
              height: 60.r,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: C.bg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: C.border),
              ),
              child: PhotoImage(p.images.first, width: 60.r, height: 60.r),
            ),
          ),
          SizedBox(width: 14.w),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              if (p.car.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  p.car,
                  style: TextStyle(color: C.muted, fontSize: 12.sp),
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                children: [
                  Text(
                    money(p.price),
                    style: TextStyle(
                      color: C.orange,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Үлдэгдэл: ${p.stock}',
                    style: TextStyle(
                      color: p.stock == 0 ? Colors.redAccent : C.muted,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => controller.remove(p),
          icon: Icon(Iconsax.trash, color: C.muted, size: 20.sp),
        ),
      ],
    ),
  );
}
