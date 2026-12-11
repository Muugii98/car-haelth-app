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
          Row(
            children: [
              Expanded(
                child: Text(
                  controller.carShortName == null
                      ? 'Түгээмэл сэлбэг'
                      : '${controller.carShortName}-д түгээмэл',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!controller.loading &&
                  controller.popularParts.length > HomeController.partsPreview)
                TextButton(
                  onPressed: controller.openCategories,
                  style: TextButton.styleFrom(
                    foregroundColor: C.orange,
                    minimumSize: const Size(minTapSize, minTapSize),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                  child: Text(
                    'Бүгдийг харах',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          if (controller.loading)
            const PartTilesSkeleton(count: HomeController.partsPreview)
          else
            // Нэг мөрөнд тэнцүү өргөнтэй хавтангууд: урт нэр 2 мөрөнд багтана.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, p) in controller.shownParts.indexed) ...[
                    if (i > 0) SizedBox(width: 10.w),
                    Expanded(
                      child: _PartTile(
                        p.name,
                        icon: p.icon,
                        onTap: () => controller.pickPart(p.name),
                      ),
                    ),
                  ],
                  // Цөөн бол хоосон зайгаар нөхөж өргөнийг ижил байлгана.
                  for (
                    var i = controller.shownParts.length;
                    i < HomeController.partsPreview;
                    i++
                  ) ...[
                    SizedBox(width: 10.w),
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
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
    padding: EdgeInsets.all(16.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: controller.openGarage,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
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
        SizedBox(height: 14.h),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Ямар '),
              TextSpan(
                text: 'сэлбэг',
                style: TextStyle(color: C.orange),
              ),
              TextSpan(text: ' хэрэгтэй вэ?'),
            ],
          ),
          style: TextStyle(
            fontSize: 17.sp,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          'Хүсэлт илгээвэл дэлгүүрүүд танд үнийн санал ирүүлнэ.',
          style: TextStyle(color: C.muted, fontSize: 13.sp, height: 1.4),
        ),
        SizedBox(height: 14.h),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            'Хүсэлт илгээх',
            height: 42.h,
            onPressed: controller.openRequest,
          ),
        ),
      ],
    ),
  );
}

/// Нүүрний түгээмэл сэлбэгийн хавтан: дээр нь дүрс, доор нь нэр (2 мөр хүртэл).
class _PartTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _PartTile(this.label, {required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: C.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: const BorderSide(color: C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20.sp, color: C.orange),
              SizedBox(height: 6.h),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.sp, height: 1.25),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
