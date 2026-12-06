import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Дэлгэрэнгүй картын мөр: дүрс, нэр (зүүн), утга (баруун).
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const InfoRow(this.icon, this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: C.orange, size: 20.sp),
      SizedBox(width: 12.w),
      Text(
        label,
        style: TextStyle(color: C.muted, fontSize: 13.sp),
      ),
      SizedBox(width: 16.w),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

/// [InfoRow]-уудын хоорондох зураас.
class InfoDivider extends StatelessWidget {
  const InfoDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: const Divider(height: 1, color: C.border),
  );
}
