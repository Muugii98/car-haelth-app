import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ShopReportPage extends GetView<ShopDashboardController> {
  const ShopReportPage({super.key});

  static const _periods = ['Өнөөдөр', '7 хоног', 'Сар'];

  @override
  Widget build(BuildContext context) => GetBuilder<ShopDashboardController>(
    builder: (_) {
      final d = controller.report;
      final top = d.top;
      return RefreshIndicator(
        color: C.orange,
        backgroundColor: C.card,
        onRefresh: controller.loadReport,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          children: [
            Text('Тайлан', style: titleStyle),
            SizedBox(height: 18.h),
            Wrap(
              spacing: 10.w,
              children: [
                for (final (i, t) in _periods.indexed)
                  Chip2(
                    t,
                    selected: controller.period == i,
                    onTap: () => controller.setPeriod(i),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            if (controller.reportLoading)
              const ReportSkeleton()
            // Ачаалж чадаагүй үед "0₮" гэх мэт хуурамч тэгүүдийг харуулахгүй.
            else if (controller.reportFailed)
              LoadError(
                onRetry: controller.loadReport,
                message: 'Тайлан ачаалж чадсангүй',
              )
            else ...[
              AppCard(
                padding: EdgeInsets.all(18.r),
                color: C.orangeDark,
                borderColor: C.orange,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ОРЛОГО',
                      style: TextStyle(
                        color: C.muted,
                        fontSize: 11.sp,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      money(d.revenue, zero: '0₮'),
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  _stat('${d.requests}', 'Ирсэн хүсэлт'),
                  SizedBox(width: 12.w),
                  _stat('${d.offers}', 'Илгээсэн санал'),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  _stat('${d.orders}', 'Захиалга'),
                  SizedBox(width: 12.w),
                  _stat('${d.rate}%', 'Санал → захиалга'),
                ],
              ),
              SizedBox(height: 26.h),
              Text(
                'Түгээмэл хүсэлтүүд',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 14.h),
              AppCard(
                padding: EdgeInsets.all(18.r),
                child: top.isEmpty
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Center(
                          child: Text(
                            'Энэ хугацаанд хүсэлт ирээгүй байна',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: C.muted, fontSize: 13.sp),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final (i, p) in top.indexed) ...[
                            if (i > 0) SizedBox(height: 14.h),
                            _bar(p.$1, p.$2, top.first.$2),
                          ],
                        ],
                      ),
              ),
            ],
          ],
        ),
      );
    },
  );

  Widget _bar(String name, int v, int max) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            '$v',
            style: TextStyle(color: C.muted, fontSize: 13.sp),
          ),
        ],
      ),
      SizedBox(height: 6.h),
      ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: LinearProgressIndicator(
          value: v / max,
          minHeight: 6.h,
          color: C.orange,
          backgroundColor: C.border,
        ),
      ),
    ],
  );

  Widget _stat(String v, String k) => Expanded(
    child: AppCard(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            v,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            k,
            style: TextStyle(color: C.muted, fontSize: 12.sp),
          ),
        ],
      ),
    ),
  );
}
