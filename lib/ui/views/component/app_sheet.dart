import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Аппын нийтлэг bottom sheet (карт өнгө, дээд булан бөөрөнхий).
class AppSheet {
  AppSheet._();

  static Future<T?> show<T>(Widget child, {bool scrollControlled = true}) =>
      Get.bottomSheet<T>(
        child,
        isScrollControlled: scrollControlled,
        backgroundColor: C.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          side: const BorderSide(color: C.border),
        ),
      );
}

/// Sheet-ийн дээд талын татах зураас.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 40.w,
    height: 4.h,
    decoration: BoxDecoration(
      color: C.border,
      borderRadius: BorderRadius.circular(4.r),
    ),
  );
}

/// Хуудасны доод талын товчны мөр (`Scaffold.bottomNavigationBar`).
/// [bordered] бол карт дэвсгэр, дээд хүрээтэй.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.child,
    this.bordered = false,
    this.horizontal = 20,
  });

  final Widget child;
  final bool bordered;

  /// Хажуугийн зай (`.w`-гүй утга).
  final double horizontal;

  @override
  Widget build(BuildContext context) {
    final bar = SafeArea(
      child: Padding(
        padding: bordered
            ? EdgeInsets.all(20.r)
            : EdgeInsets.fromLTRB(horizontal.w, 8.h, horizontal.w, 12.h),
        child: child,
      ),
    );
    if (!bordered) return bar;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: C.card,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: bar,
    );
  }
}
