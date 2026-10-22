import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthField extends StatelessWidget {
  final String label, hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final int? maxLength;
  final Widget? suffix;
  final bool digitsOnly;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.maxLength,
    this.suffix,
    this.digitsOnly = false,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 8.h),
      TextFormField(
        controller: controller,
        validator: validator,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLength: maxLength,
        maxLines: obscure ? 1 : maxLines,
        readOnly: readOnly,
        onTap: onTap,
        inputFormatters: digitsOnly
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        style: TextStyle(fontSize: 13.sp),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: TextStyle(color: C.muted, fontSize: 13.sp),
          prefixIcon: Icon(icon, color: C.orange, size: 20.sp),
          suffixIcon: suffix,
          filled: true,
          fillColor: C.card,
          contentPadding: EdgeInsets.symmetric(vertical: 18.h),
          enabledBorder: _border(C.border),
          focusedBorder: _border(C.orange, 1.5),
          errorBorder: _border(Colors.redAccent),
          focusedErrorBorder: _border(Colors.redAccent, 1.5),
          errorStyle: TextStyle(fontSize: 11.sp),
        ),
      ),
    ],
  );

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16.r),
    borderSide: BorderSide(color: c, width: w),
  );
}
