import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/home-menu/home_request_widgets.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/count_tab.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<HomeController>(
    builder: (_) => SmartRefresher(
      controller: controller.refreshController,
      enablePullDown: true,
      onRefresh: controller.onRefresh,
      header: const WaterDropMaterialHeader(
        backgroundColor: C.card,
        color: C.orange,
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          _header(),
          SizedBox(height: 18.h),
          _searchCard(),
          SizedBox(height: 26.h),
          Text(
            controller.carShortName == null
                ? 'Түгээмэл сэлбэг'
                : '${controller.carShortName}-д түгээмэл',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 14.h),
          if (controller.loading)
            const ChipsSkeleton()
          else
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final p in controller.popularParts)
                  GestureDetector(
                    onTap: () => controller.pickPart(p.name),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color: C.card,
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(color: C.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(p.icon, size: 18.sp, color: C.orange),
                          SizedBox(width: 10.w),
                          Text(
                            p.name,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          SizedBox(height: 26.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Миний хүсэлтүүд',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (controller.loading)
            const RequestCardsSkeleton()
          else if (controller.requestsFailed && controller.requests.isEmpty)
            LoadError(onRetry: controller.retry)
          else ...[
            Row(
              children: [
                for (final (i, t) in HomeController.requestTabs.indexed) ...[
                  if (i > 0) SizedBox(width: 8.w),
                  Expanded(
                    child: CountTab(
                      label: t,
                      count: controller.tabCount(i),
                      on: controller.requestTab == i,
                      onTap: () => controller.setRequestTab(i),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 14.h),
            if (controller.shownRequests.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: Center(
                  child: Text(
                    controller.requests.isEmpty
                        ? 'Хүсэлт илгээгээгүй байна'
                        : switch (controller.requestTab) {
                            0 => 'Идэвхтэй хүсэлт алга',
                            1 => 'Захиалга өгсөн хүсэлт алга',
                            _ => 'Хаагдсан хүсэлт алга',
                          },
                    style: TextStyle(color: C.muted, fontSize: 13.sp),
                  ),
                ),
              ),
            for (final r in controller.shownRequests) ...[
              RequestCard(r, onOpenOffers: () => controller.openOffers(r)),
              SizedBox(height: 12.h),
            ],
          ],
        ],
      ),
    ),
  );

  Widget _header() => Row(
    children: [
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: Image.asset('assets/images/logo.png', height: 26.h),
        ),
      ),
      Semantics(
        button: true,
        label: controller.unread > 0
            ? 'Мэдэгдэл, ${controller.unread} уншаагүй'
            : 'Мэдэгдэл',
        child: GestureDetector(
          onTap: controller.openNotifications,
          child: Container(
            width: 46.r,
            height: 46.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: C.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Iconsax.notification),
                if (controller.unread > 0)
                  Positioned(
                    top: 11,
                    right: 12,
                    child: Container(
                      width: 9.r,
                      height: 9.r,
                      decoration: const BoxDecoration(
                        color: C.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _searchCard() => AppCard(
    padding: EdgeInsets.all(18.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: controller.openGarage,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: C.orangeDark,
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(color: C.orangeBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.car, size: 18.sp, color: C.orange),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    controller.carLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Icon(
                  controller.hasCar ? Iconsax.arrow_down_1 : Iconsax.add,
                  size: 16.sp,
                  color: C.muted,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 18.h),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Ямар '),
              TextSpan(
                text: 'сэлбэг',
                style: TextStyle(color: C.orange),
              ),
              TextSpan(text: '\nхэрэгтэй вэ?'),
            ],
          ),
          style: TextStyle(
            fontSize: 18.sp,
            height: 1.15,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          'Хүсэлт илгээвэл дэлгүүрүүд танд үнийн санал ирүүлнэ.',
          style: TextStyle(color: C.muted, fontSize: 13.sp, height: 1.4),
        ),
        SizedBox(height: 18.h),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            'Хүсэлт илгээх',
            onPressed: controller.openRequest,
          ),
        ),
      ],
    ),
  );
}
