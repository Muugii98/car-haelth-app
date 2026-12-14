import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/legal_ctrl.dart';
import 'package:car_health/core/utils/html_text.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Хууль эрх зүйн дотоод хуудас: API-аар авсан нөхцөл / бодлогыг харуулна.
/// type=2 үйлчилгээний нөхцөл, type=3 нууцлалын бодлого.
class LegalPage extends GetView<LegalController> {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fallback = controller.type == 2
        ? 'Үйлчилгээний нөхцөл'
        : 'Нууцлалын бодлого';
    return Scaffold(
      appBar: BackHeader(controller.title.isEmpty ? fallback : controller.title),
      body: GetBuilder<LegalController>(
        builder: (_) {
          if (controller.loading) {
            return skPage([
              skLine(w: 180.w, h: 16.h),
              SizedBox(height: 14.h),
              skLine(),
              SizedBox(height: 8.h),
              skLine(w: 220.w),
              SizedBox(height: 16.h),
              skLine(),
              SizedBox(height: 8.h),
              skLine(w: 150.w),
            ]);
          }
          if (controller.failed) {
            return Center(child: LoadError(onRetry: controller.load));
          }
          final blocks = htmlToBlocks(controller.body);
          return RefreshIndicator(
            color: C.orange,
            backgroundColor: C.card,
            onRefresh: controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
              children: [
                if (controller.title.isNotEmpty) ...[
                  Text(
                    controller.title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
                for (final b in blocks) ...[
                  if (b.heading)
                    Padding(
                      padding: EdgeInsets.only(top: 14.h, bottom: 6.h),
                      child: Text(
                        b.text,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Text(
                        b.text,
                        style: TextStyle(
                          color: C.muted,
                          fontSize: 12.5.sp,
                          height: 1.55,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
