import 'package:car_health/ui/views/component/missing_args_view.dart';
import 'package:car_health/core/models/category/category_model.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/category/category_detail_ctrl.dart';
import 'package:car_health/core/models/category/part_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/dashed_button.dart';
import 'package:car_health/ui/views/component/icon_box.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/search_field.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CategoryDetailPage extends GetView<CategoryDetailController> {
  const CategoryDetailPage({super.key});

  @override
  Widget build(BuildContext context) => Get.arguments is! Category
      ? const MissingArgsView()
      : Scaffold(
          appBar: BackHeader(
            controller.category.name,
            subtitle: controller.carShort,
          ),
          body: GetBuilder<CategoryDetailController>(
            builder: (_) {
              final parts = controller.parts;
              return ListView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                children: [
                  SearchField('Сэлбэг хайх', controller: controller.search),
                  SizedBox(height: 12.h),
                  Text(
                    'Сэлбэг, байрлалаа сонговол хүсэлт бөглөгдсөн байдлаар нээгдэнэ.',
                    style: TextStyle(
                      color: C.muted,
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  if (parts.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Center(
                        child: Text(
                          'Олдсонгүй',
                          style: TextStyle(color: C.muted, fontSize: 13.sp),
                        ),
                      ),
                    ),
                  for (final (i, p) in parts.indexed) ...[
                    _partCard(p, i == controller.selected, i),
                    SizedBox(height: 12.h),
                  ],
                  DashedButton(
                    label: 'Олдохгүй байна уу? Өөрөө бичих',
                    onTap: controller.writeOwn,
                  ),
                ],
              );
            },
          ),
        );

  Widget _partCard(Part p, bool on, int i) => AppCard(
    borderColor: on ? C.orange : C.border,
    padding: EdgeInsets.all(14.r),
    onTap: () => controller.select(i),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconBox(p.icon, size: 40.r),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    p.hint,
                    style: TextStyle(color: C.muted, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: on ? C.orange : C.orangeDark,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Хүсэлт',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: on ? C.onBrand : C.orange,
                ),
              ),
            ),
          ],
        ),
        if (on) ...[
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: const Divider(height: 1, color: C.border),
          ),
          if (p.positions.isNotEmpty) ...[
            Text(
              'Байрлал сонгох',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final (k, t) in p.positions.indexed)
                  Chip2(
                    t,
                    selected: controller.position == k,
                    onTap: () => controller.setPosition(k),
                  ),
              ],
            ),
            SizedBox(height: 14.h),
          ],
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              'Хүсэлт рүү үргэлжлүүлэх',
              height: 42.h,
              onPressed: controller.proceed,
            ),
          ),
        ],
      ],
    ),
  );
}
