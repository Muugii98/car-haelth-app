import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/profile/profile_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/profile/wallet_card.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<AppController>(
    builder: (app) {
      final items = [
        (Iconsax.car, 'Миний гараж', controller.openGarage),
        (Iconsax.receipt_2, 'Миний захиалга', controller.openOrders),
        (Iconsax.location, 'Хүргэлтийн хаяг', () => Get.toNamed('/addresses')),
        if (!app.isTester)
          (Iconsax.card, 'Төлбөрийн хэрэгсэл', () => Get.toNamed('/payment-methods')),
        if (!app.isShop)
          (Iconsax.calendar_1, 'Сануулга', () => Get.toNamed('/reminders')),
        (Iconsax.notification, 'Мэдэгдэл', () => Get.toNamed('/notifications')),
        (Iconsax.message_question, 'Тусламж', () => Get.toNamed('/help')),
      ];
      return ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Text('Профайл', style: titleStyle),
          SizedBox(height: 18.h),
          WalletCard(app),
          SizedBox(height: 18.h),
          Container(
            decoration: BoxDecoration(
              color: C.card,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: C.border),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (final (i, it) in items.indexed) ...[
                    ListTile(
                      onTap: it.$3,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 6.h,
                      ),
                      leading: Icon(it.$1, color: C.orange),
                      title: Text(
                        it.$2,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: const Icon(
                        Iconsax.arrow_right_3,
                        color: C.muted,
                      ),
                    ),
                    if (i < items.length - 1)
                      const Divider(height: 1, color: C.border),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 18.h),
          _DangerTile(Iconsax.logout, 'Гарах', controller.logout),
          // Зөвхөн шалгагчийн (role 6) дансанд: бусад эрхэд энэ товч харагдахгүй.
          if (app.isTester) ...[
            SizedBox(height: 12.h),
            _DangerTile(
              Iconsax.trash,
              'Бүртгэл устгах',
              controller.deleteAccount,
            ),
          ],
        ],
      );
    },
  );
}

class _DangerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DangerTile(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, color: C.danger, size: 22.sp),
        SizedBox(width: 14.w),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: C.danger,
            ),
          ),
        ),
      ],
    ),
  );
}
