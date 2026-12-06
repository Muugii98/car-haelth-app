import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? height;

  /// true бол spinner харуулж, дахин дарагдахгүй.
  final bool loading;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.height,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final h = tapSize(height ?? 46.h);
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(h * .3);
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: enabled ? C.brandGradient : null,
        boxShadow: enabled ? C.brandGlow : null,
      ),
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: C.onBrand,
          disabledBackgroundColor: C.surface2,
          disabledForegroundColor: C.muted,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
        child: loading
            ? SizedBox(
                width: 20.r,
                height: 20.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: C.muted,
                ),
              )
            : Text(label),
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
    height: tapSize(40.h),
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
