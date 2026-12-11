import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/order/order_model.dart';
import 'package:car_health/core/models/order/payment_flow.dart';
import 'package:car_health/core/models/order/shop_order_model.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Шилжүүлгийн захиалгын дэлгүүрт харагдах хэсэг: гүйлгээний утга, төлсөн цаг,
/// хэрэглэгчийн хавсаргасан баримт, төлөвийн тайлбар.
class ShopOrderTransferInfo extends StatelessWidget {
  const ShopOrderTransferInfo(this.order, {super.key});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final hint = PaymentFlow.shopHint(o.status);
    final receipt = o.receiptUrl;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: C.surface4,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: o.status == OrderStatus.disputed ? C.danger : C.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (o.referenceCode.isNotEmpty)
            _row(
              Iconsax.receipt_text,
              'Гүйлгээний утга',
              o.referenceCode,
              accent: true,
            ),
          if (o.paidAt != null) ...[
            SizedBox(height: 8.h),
            _row(
              Iconsax.clock,
              'Төлсөн гэж мэдэгдсэн',
              formatShortDateTime(o.paidAt!),
            ),
          ],
          if (receipt != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                GestureDetector(
                  onTap: () => PhotoViewerPage.open([receipt], 0),
                  child: Container(
                    width: 64.r,
                    height: 64.r,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: C.bg,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: C.border),
                    ),
                    child: PhotoImage(receipt, width: 64.r, height: 64.r),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Хэрэглэгчийн хавсаргасан гүйлгээний зураг · дарж томруулна',
                    style: TextStyle(color: C.muted, fontSize: 11.sp),
                  ),
                ),
              ],
            ),
          ],
          if (hint != null) ...[
            SizedBox(height: 12.h),
            Text(
              hint,
              style: TextStyle(
                color: o.status == OrderStatus.disputed ? C.danger : C.muted,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    IconData icon,
    String label,
    String value, {
    bool accent = false,
  }) => Row(
    children: [
      Icon(icon, color: C.muted, size: 15.sp),
      SizedBox(width: 8.w),
      Text(
        label,
        style: TextStyle(color: C.muted, fontSize: 12.sp),
      ),
      const Spacer(),
      Text(
        value,
        style: TextStyle(
          color: accent ? C.orange : C.text,
          fontSize: 12.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
