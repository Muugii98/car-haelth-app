import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/ui/views/shop/shop_home_page.dart';
import 'package:car_health/ui/views/shop/shop_profile_page.dart';
import 'package:car_health/ui/views/shop/shop_report_page.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Дэлгүүрийн эрхээр нэвтэрсэн үеийн үндсэн хуудас: Нүүр · Тайлан · Профайл.
class ShopMainPage extends GetView<ShopDashboardController> {
  const ShopMainPage({super.key});

  static const _tabs = [
    (Iconsax.home_2, 'Нүүр'),
    (Iconsax.chart_2, 'Тайлан'),
    (Iconsax.user, 'Профайл'),
  ];

  @override
  Widget build(BuildContext context) {
    const pages = [ShopHomePage(), ShopReportPage(), ShopProfilePage()];
    return GetBuilder<ShopDashboardController>(
      builder: (_) {
        final i = controller.navIndex;
        return Scaffold(
          body: SafeArea(
            child: IndexedStack(index: i, children: pages),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: C.card,
              border: Border(top: BorderSide(color: C.border)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  for (final (k, t) in _tabs.indexed) _tab(t.$1, t.$2, k, i),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tab(IconData icon, String label, int k, int current) {
    final on = k == current;
    return Expanded(
      child: Semantics(
        selected: on,
        child: InkWell(
          onTap: () => controller.setNav(k),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(height: 3, color: on ? C.orange : Colors.transparent),
              SizedBox(height: 10.h),
              Icon(icon, color: on ? C.orange : C.muted),
              SizedBox(height: 4.h),
              Text(
                label,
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
}
