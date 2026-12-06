import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/category/category_ctrl.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/ui/views/component/search_field.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class CategoryPage extends GetView<CategoryController> {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<CategoryController>(
    builder: (_) => RefreshIndicator(
      color: C.orange,
      backgroundColor: C.card,
      onRefresh: () => controller.load(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Text('Ангилал', style: titleStyle),
          SizedBox(height: 6.h),
          Text(
            'Хайж буй сэлбэгийнхээ ангилалыг сонгоно уу',
            style: TextStyle(color: C.muted, fontSize: 13.sp),
          ),
          SizedBox(height: 18.h),
          SearchField(
            'Ангилал, сэлбэг хайх',
            controller: controller.search,
            onChanged: controller.onSearch,
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Text(
                'Шүүлт:',
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
              SizedBox(width: 10.w),
              Flexible(
                child: controller.hasCar
                    ? Chip2(
                        '${controller.carLabel}-д тохирох',
                        icon: Iconsax.car,
                        selected: controller.filterByCar,
                        onTap: controller.toggleFilter,
                      )
                    : Chip2(
                        'Машин нэмэх',
                        icon: Iconsax.add_circle,
                        onTap: controller.toggleFilter,
                      ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          if (controller.loading)
            const CategoryGridSkeleton()
          else if (controller.failed &&
              !controller.searching &&
              controller.shownCategories.isEmpty)
            LoadError(
              onRetry: () => controller.load(force: true),
              message: 'Ангилал ачаалж чадсангүй',
            )
          else if (controller.shownCategories.isEmpty &&
              controller.foundParts.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 50.h),
              child: Center(
                child: Text(
                  controller.searching
                      ? 'Хайлтад тохирох ангилал, сэлбэг олдсонгүй'
                      : 'Ангилал алга',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
              ),
            )
          else ...[
            if (controller.foundParts.isNotEmpty) ...[
              Text(
                'Сэлбэг',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: 10.w,
                runSpacing: 10.h,
                children: [
                  for (final p in controller.foundParts)
                    Chip2(
                      p.name,
                      icon: p.icon,
                      onTap: () => controller.pickPart(p),
                    ),
                ],
              ),
              SizedBox(height: 22.h),
            ],
            if (controller.shownCategories.isNotEmpty)
              GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: .86,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final c in controller.shownCategories) _tile(c),
                ],
              ),
          ],
        ],
      ),
    ),
  );

  Widget _tile(Category c) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: C.border),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [C.surface3, Color(0xFF121212)],
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22.r),
          onTap: () => controller.open(c),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18.r),
                    gradient: C.warmGradient,
                    border: Border.all(color: C.orange.withValues(alpha: .28)),
                    boxShadow: [
                      BoxShadow(
                        color: C.orange.withValues(alpha: .14),
                        blurRadius: 14,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Icon(c.icon, color: C.orange, size: 26.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  c.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5.sp,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
