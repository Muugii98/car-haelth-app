import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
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
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopProductsPage extends GetView<ShopProductsController> {
  const ShopProductsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BackHeader(
      appController.isRepair ? 'Үйлчилгээ, бараа' : 'Барааны жагсаалт',
      eyebrow: appController.businessName,
    ),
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
                  if (controller.products.isEmpty && controller.failed)
                    LoadError(
                      onRetry: controller.load,
                      message: 'Ачаалж чадсангүй',
                    )
                  else if (controller.products.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 60.h),
                      child: Center(
                        child: Text(
                          'Бараа нэмээгүй байна',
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
    bottomNavigationBar: BottomActionBar(
      child: PrimaryButton(
        '+ Бараа нэмэх',
        onPressed: () {
          controller.resetForm();
          AppSheet.show(AddProductSheet(controller));
        },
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
                      color: p.stock == 0 ? C.danger : C.muted,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Устгах',
          onPressed: () => controller.remove(p),
          icon: Icon(Iconsax.trash, color: C.muted, size: 20.sp),
        ),
      ],
    ),
  );
}
