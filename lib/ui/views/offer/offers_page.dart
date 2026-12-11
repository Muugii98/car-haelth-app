import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/ui/views/offer/compare_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class OffersPage extends GetView<OffersController> {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<OffersController>(
    builder: (_) => Scaffold(
      appBar: BackHeader('Ирсэн саналууд', subtitle: controller.subtitle),
      body: controller.loading
          ? skPage([
              Row(
                children: [
                  skBox(150.w, 44.h, r: 22.r),
                  SizedBox(width: 10.w),
                  skBox(90.w, 44.h, r: 22.r),
                  SizedBox(width: 10.w),
                  skBox(70.w, 44.h, r: 22.r),
                ],
              ),
              SizedBox(height: 16.h),
              const OfferCardsSkeleton(),
            ])
          : RefreshIndicator(
              color: C.orange,
              backgroundColor: C.card,
              onRefresh: controller.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(20.r),
                children: [
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: [
                      for (final (i, t) in [
                        'Хямд нь эхэндээ',
                        'Үнэлгээ',
                        'Шинэ',
                      ].indexed)
                        Chip2(
                          t,
                          selected: controller.sort == i,
                          onTap: () => controller.setSort(i),
                        ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: [
                      for (final (i, t)
                          in OffersController.conditionFilters.indexed)
                        Chip2(
                          t,
                          selected: controller.condition == i,
                          onTap: () => controller.setCondition(i),
                        ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  if (controller.list.isEmpty && controller.failed)
                    LoadError(
                      onRetry: controller.load,
                      message: 'Саналыг ачаалж чадсангүй',
                    )
                  else if (controller.list.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 60.h),
                      child: Center(
                        child: Text(
                          'Одоогоор санал ирээгүй байна.\nДэлгүүрүүд саналаа илгээхэд энд харагдана.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: C.muted,
                            fontSize: 13.sp,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  for (final (idx, o) in controller.list.indexed) ...[
                    _offerCard(
                      o,
                      cheapest:
                          controller.sort == 0 &&
                          idx == 0 &&
                          controller.list.length > 1,
                    ),
                    SizedBox(height: 14.h),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: GetBuilder<OffersController>(
        id: OffersController.compareId,
        builder: (_) => controller.compareIds.length >= 2
            ? BottomActionBar(
                child: Row(
                  children: [
                    OutlineBtn('Цэвэрлэх', onPressed: controller.clearCompare),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: PrimaryButton(
                        'Харьцуулах (${controller.compareIds.length})',
                        height: 46.h,
                        onPressed: () => showCompareSheet(controller),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    ),
  );

  Widget _offerCard(Offer o, {required bool cheapest}) => AppCard(
    padding: EdgeInsets.zero,
    borderColor: cheapest ? C.orange : C.border,
    onTap: () => controller.openDetail(o),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (cheapest)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: C.orange.withValues(alpha: .14),
              borderRadius: BorderRadius.vertical(top: Radius.circular(19.r)),
            ),
            child: Row(
              children: [
                Icon(Iconsax.medal_star, color: C.orange, size: 15.sp),
                SizedBox(width: 6.w),
                Text(
                  'Хамгийн хямд санал',
                  style: TextStyle(
                    color: C.orange,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShopLogo(o.logo, size: 56.r),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.shop,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        // Дэлгүүрийн нэр, байршил баталгаажуулсны дараа л харагдана.
                        _meta(Iconsax.bag_2, o.salesLabel),
                        if (o.rating > 0 || o.age.isNotEmpty) ...[
                          SizedBox(height: 3.h),
                          _meta(
                            o.rating > 0 ? Iconsax.star1 : Iconsax.clock,
                            [
                              if (o.rating > 0)
                                '${o.rating} (${o.ratingCount})',
                              if (o.age.isNotEmpty) o.age,
                            ].join(' · '),
                            iconColor: o.rating > 0 ? C.orange : C.muted,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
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
              if (o.condition.isNotEmpty || o.warranty.isNotEmpty) ...[
                SizedBox(height: 14.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    if (o.condition.isNotEmpty) Tag(o.condition),
                    if (o.warranty.isNotEmpty) Tag(o.warranty, accent: true),
                  ],
                ),
              ],
              if (o.note.isNotEmpty) ...[
                SizedBox(height: 10.h),
                Text(
                  o.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ),
              ],
              if (o.images.isNotEmpty) ...[SizedBox(height: 14.h), _thumbs(o)],
              SizedBox(height: 2.h),
              GetBuilder<OffersController>(
                id: OffersController.compareId,
                builder: (_) => Semantics(
                  // Картын semantics-тай нийлэхгүй, тусдаа checkbox болно.
                  container: true,
                  checked: controller.isCompared(o),
                  label: 'Харьцуулах',
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => controller.toggleCompare(o),
                    child: ConstrainedBox(
                      // Дарах талбай хамгийн багадаа [minTapSize].
                      constraints: const BoxConstraints(minHeight: minTapSize),
                      child: Row(
                        children: [
                          Icon(
                            controller.isCompared(o)
                                ? Iconsax.tick_square5
                                : Iconsax.tick_square,
                            size: 20.sp,
                            color: controller.isCompared(o)
                                ? C.orange
                                : C.muted,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Харьцуулах',
                            style: TextStyle(
                              color: controller.isCompared(o)
                                  ? C.orange
                                  : C.muted,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: OutlineBtn(
                      'Дэлгэрэнгүй',
                      onPressed: () => controller.openDetail(o),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: PrimaryButton(
                      o.ordered ? 'Төлбөр' : 'Сонгох',
                      height: 40.h,
                      onPressed: () => controller.choose(o),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _meta(IconData icon, String text, {Color iconColor = C.muted}) => Row(
    children: [
      Icon(icon, color: iconColor, size: 14.sp),
      SizedBox(width: 5.w),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: C.muted, fontSize: 12.sp),
        ),
      ),
    ],
  );

  /// Барааны зургууд (4 хүртэл), үлдсэнийг "+N" гэж харуулна.
  Widget _thumbs(Offer o) {
    const max = 4;
    final shown = o.images.take(max).toList();
    final extra = o.images.length - max;
    return SizedBox(
      height: 60.r,
      child: Row(
        children: [
          for (final (i, p) in shown.indexed)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                onTap: () => PhotoViewerPage.open(o.images, i),
                child: Container(
                  width: 60.r,
                  height: 60.r,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: C.bg,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: C.border),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PhotoImage(p, width: 60.r, height: 60.r),
                      if (i == max - 1 && extra > 0)
                        Container(
                          color: C.scrim,
                          alignment: Alignment.center,
                          child: Text(
                            '+$extra',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
