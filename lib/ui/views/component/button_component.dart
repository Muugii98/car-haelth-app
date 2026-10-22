import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? height;
  const PrimaryButton(this.label, {super.key, this.onPressed, this.height});

  @override
  Widget build(BuildContext context) {
    final h = height ?? 46.h;
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(h * .3);
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: enabled ? C.brandGradient : null,
        boxShadow: enabled ? C.brandGlow : null,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.black,
          disabledBackgroundColor: const Color(0xFF2A2A2A),
          disabledForegroundColor: C.muted,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

class OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const OutlineBtn(this.label, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40.h,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: C.text,
        side: const BorderSide(color: C.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    ),
  );
}
