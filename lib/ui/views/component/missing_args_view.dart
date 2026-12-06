import 'package:car_health/core/constants/values.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Хуудас шаардлагатай `Get.arguments`-гүй нээгдвэл (hot restart, deep link,
/// буруу дуудлага) crash хийхийн оронд харуулах дэлгэц.
class MissingArgsView extends StatelessWidget {
  const MissingArgsView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Мэдээлэл олдсонгүй'),
    body: Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Text(
          'Энэ хуудасны мэдээлэл олдсонгүй. Буцаад дахин оролдоно уу.',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 14.sp),
        ),
      ),
    ),
  );
}
