import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/ui/views/category/category_page.dart';
import 'package:car_health/ui/views/garage/garage_page.dart';
import 'package:car_health/ui/views/home-menu/home_page.dart';
import 'package:car_health/ui/views/home-menu/profile_page.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class MainPage extends GetView<MainController> {
  const MainPage({super.key});

  /// Таб бүр: (icon, active icon, нэр). Төвд "Хүсэлт" тусгай товч байрлана.
  static const _left = [
    (Iconsax.home_2, Iconsax.home_2, 'Нүүр'),
    (Iconsax.category, Iconsax.category, 'Ангилал'),
  ];
  static const _right = [
    (Iconsax.car, Iconsax.car, 'Гараж'),
    (Iconsax.user, Iconsax.user, 'Профайл'),
  ];

  @override
  Widget build(BuildContext context) {
    const pages = [HomePage(), CategoryPage(), GaragePage(), ProfilePage()];
    return GetBuilder<MainController>(
      builder: (_) {
        final i = controller.selectedIndex;
        return Scaffold(
          body: SafeArea(
            child: IndexedStack(index: i, children: pages),
          ),
          // Төвийн "Хүсэлт" товчийг FAB болгож байрлуулна: доод самбараас дээш
          // цухуйсан хэсэг нь ч дарагдана (Transform-оор шилжүүлсэн хэсэг дарагддаггүй).
          floatingActionButton: _requestButton(),
          floatingActionButtonLocation: _RequestButtonLocation(
            10.h + MediaQuery.viewPaddingOf(context).bottom,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: C.card,
              border: Border(top: BorderSide(color: C.border)),
            ),
            child: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var k = 0; k < _left.length; k++) _tab(_left[k], k, i),
                  const Expanded(child: SizedBox()),
                  for (var k = 0; k < _right.length; k++)
                    _tab(_right[k], k + _left.length, i),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tab((IconData, IconData, String) it, int k, int current) {
    final on = k == current;
    return Expanded(
      child: Semantics(
        selected: on,
        child: InkWell(
          onTap: () => controller.updateTabSelection(k),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(height: 3, color: on ? C.orange : Colors.transparent),
              SizedBox(height: 10.h),
              Icon(on ? it.$2 : it.$1, color: on ? C.orange : C.muted),
              SizedBox(height: 4.h),
              Text(
                it.$3,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: on ? C.orange : C.muted,
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _requestButton() => Semantics(
    button: true,
    label: 'Хүсэлт илгээх',
    child: GestureDetector(
      onTap: () => Get.toNamed('/request'),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58.r,
            height: 58.r,
            decoration: BoxDecoration(
              gradient: C.brandGradient,
              shape: BoxShape.circle,
              border: Border.all(color: C.bg, width: 4.w),
              boxShadow: C.brandGlow,
            ),
            child: Icon(Iconsax.add, color: C.onBrand, size: 32.sp),
          ),
          SizedBox(height: 2.h),
          Text(
            'Хүсэлт',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: C.orange,
            ),
          ),
        ],
      ),
    ),
  );
}

/// "Хүсэлт" товчийг доод самбарын төвд, шошгыг нь бусад табын шошготой нэг
/// түвшинд байрлуулна.
class _RequestButtonLocation extends FloatingActionButtonLocation {
  const _RequestButtonLocation(this.bottomGap);

  /// Дэлгэцийн доод ирмэгээс шошго хүртэлх зай: `_tab`-ийн сүүлийн SizedBox +
  /// системийн доод зай (home indicator).
  final double bottomGap;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) => Offset(
    (g.scaffoldSize.width - g.floatingActionButtonSize.width) / 2,
    g.scaffoldSize.height - bottomGap - g.floatingActionButtonSize.height,
  );

  // Таб солих бүрт шинэ instance үүсдэг. Тэнцүү гэж үзэхгүй бол Scaffold
  // байрлал өөрчлөгдлөө гэж үзээд товчийг анивчуулж (scale/fade) хөдөлгөнө.
  @override
  bool operator ==(Object other) =>
      other is _RequestButtonLocation && other.bottomGap == bottomGap;

  @override
  int get hashCode => bottomGap.hashCode;
}
