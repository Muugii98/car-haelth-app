import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/models/request/my_request_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter/material.dart';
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
            '${controller.car.name.split(' · ').first.replaceFirst('Toyota ', '')}-д түгээмэл',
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
          else ...[
            Row(
              children: [
                for (final (i, t) in HomeController.requestTabs.indexed) ...[
                  if (i > 0) SizedBox(width: 8.w),
                  Expanded(child: _tab(t, controller.tabCount(i), i)),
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
              _requestCard(r),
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
      GestureDetector(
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
              border: Border.all(color: const Color(0xFF5A3322)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.car, size: 18.sp, color: C.orange),
                SizedBox(width: 10.w),
                Text(
                  '${controller.car.name} · ${controller.car.year}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 10.w),
                Icon(Iconsax.arrow_down_1, size: 16.sp, color: C.muted),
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

  Widget _tab(String label, int count, int i) {
    final on = controller.requestTab == i;
    return GestureDetector(
      onTap: () => controller.setRequestTab(i),
      child: Container(
        height: 42.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: on ? C.orangeDark : C.card,
          borderRadius: BorderRadius.circular(21.r),
          border: Border.all(color: on ? C.orange : C.border),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: on ? C.orange : C.text,
                ),
              ),
              SizedBox(width: 6.w),
              Container(
                constraints: BoxConstraints(minWidth: 20.r),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: on ? C.orange : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: on ? Colors.black : C.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _requestCard(MyRequest r) {
    final ordered = r.status == 'accepted';
    final closed = r.status == 'closed' || r.status == 'cancelled';
    final has = r.offers > 0 && !ordered && !closed;
    final (label, bg, fg, icon) = ordered
        ? ('Захиалга өгсөн', C.orangeDark, C.orange, Iconsax.tick_circle)
        : closed
        ? ('Хаагдсан', const Color(0xFF2A2A2A), C.muted, null)
        : has
        ? ('${r.offers} санал ирлээ', C.orange, Colors.black, null)
        : ('Хүлээгдэж байна', const Color(0xFF2A2A2A), C.muted, null);
    return AppCard(
      // Захиалга өгсөн хүсэлт дээр дарвал захиалгын хуудас, бусад үед ирсэн саналууд.
      onTap: ordered
          ? () => Get.toNamed('/orders')
          : () => controller.openOffers(r),
      borderColor: ordered ? C.orange.withValues(alpha: .5) : C.border,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  r.age,
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12.r),
              border: ordered
                  ? Border.all(color: C.orange.withValues(alpha: .5))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: 16.sp),
                  SizedBox(width: 6.w),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
