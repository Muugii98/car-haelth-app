import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IconBox extends StatelessWidget {
  final IconData icon;
  final double? size;
  const IconBox(this.icon, {super.key, this.size});

  @override
  Widget build(BuildContext context) {
    final s = size ?? 52.r;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: C.orangeDark,
        borderRadius: BorderRadius.circular(s * .3),
      ),
      child: Icon(icon, color: C.orange, size: s * .5),
    );
  }
}
