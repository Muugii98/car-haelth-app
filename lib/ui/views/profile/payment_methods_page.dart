import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/payment/payment_ctrl.dart';
// import 'package:car_health/core/controllers/profile/profile_ctrl.dart'; // TODO(top-up)
// import 'package:car_health/core/utils/money.dart'; // TODO(top-up)
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/payment_badge.dart';
// import 'package:car_health/ui/views/profile/top_up_sheet.dart'; // TODO(top-up)
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Төлбөрийн хэрэгслүүд: StorePay, Pocket (данс түр хаагдсан).
class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Төлбөрийн хэрэгсэл', eyebrow: 'Профайл'),
    body: GetBuilder<AppController>(
      builder: (app) => ListView(
        padding: EdgeInsets.all(20.r),
        children: [
          for (final m in PaymentController.methods) ...[
            AppCard(
              padding: EdgeInsets.all(18.r),
              child: Row(
                children: [
                  PaymentBadge(m.$1, asset: m.$4, size: 44.r),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.$2,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          // TODO(top-up): данс идэвхжвэл үлдэгдлийг харуулна:
                          // m.$5 == 'wallet'
                          //     ? 'Үлдэгдэл: ${money(app.balance, zero: '0₮')}'
                          //     : m.$3,
                          m.$3,
                          style: TextStyle(color: C.muted, fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                  // TODO(top-up): Данс цэнэглэх түр хаагдсан.
                  // if (i == 0)
                  //   GestureDetector(
                  //     onTap: () => Get.bottomSheet(
                  //       TopUpSheet(Get.find<ProfileController>()),
                  //       isScrollControlled: true,
                  //       backgroundColor: C.card,
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.vertical(
                  //           top: Radius.circular(24.r),
                  //         ),
                  //       ),
                  //     ),
                  //     child: Text(
                  //       '+ Цэнэглэх',
                  //       style: TextStyle(
                  //         color: C.orange,
                  //         fontSize: 13.sp,
                  //         fontWeight: FontWeight.w700,
                  //       ),
                  //     ),
                  //   ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
          ],
          SizedBox(height: 8.h),
          Text(
            'Захиалга хийхдээ эдгээрийн аль нэгээр төлнө.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 12.sp),
          ),
        ],
      ),
    ),
  );
}
