import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Агуулгын дээгүүр хөвөх үндсэн товч. Доод талд дэвсгэртэй зурвас байхгүй,
/// харин агуулга товчны ард зөөлөн бүдгэрнэ.
class FloatingBottom extends StatelessWidget {
  final Widget content;
  final Widget button;

  /// Агуулгын жагсаалт товчинд бүрхэгдэхгүйн тулд ListView-ийн доод зай.
  static double get contentPadding => 100.h;

  const FloatingBottom({
    super.key,
    required this.content,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Stack(
      children: [
        Positioned.fill(child: content),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Container(
              height: 110.h + bottom,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), C.bg],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 20.w,
          right: 20.w,
          bottom: bottom + 16.h,
          child: button,
        ),
      ],
    );
  }
}
