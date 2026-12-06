import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Зургийн булан дахь "×" (устгах) товч. Харагдах дугуй нь жижиг ч дарах
/// талбай нь 40px орчим, зургийн дотор талд байрлана (жагсаалтад тасрахгүй).
/// `Stack` дотор `Positioned(top: 0, right: <зургийн margin>)`-оор байрлуулна.
class PhotoRemoveButton extends StatelessWidget {
  final VoidCallback onTap;
  const PhotoRemoveButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Зураг устгах',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(6.r),
        child: Container(
          width: 28.r,
          height: 28.r,
          decoration: BoxDecoration(
            color: C.card,
            shape: BoxShape.circle,
            border: Border.all(color: C.border),
          ),
          child: Icon(Icons.close_rounded, size: 16.sp),
        ),
      ),
    ),
  );
}
