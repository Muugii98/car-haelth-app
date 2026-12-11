import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'values.dart';

ThemeData buildTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: C.bg,
  colorScheme: const ColorScheme.dark(primary: C.orange, surface: C.card),
  useMaterial3: true,
  // iOS/Android дээр ижил харагдахын тулд системийн фонтын оронд Manrope.
  fontFamily: 'Manrope',
  appBarTheme: const AppBarTheme(
    backgroundColor: C.bg,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  textTheme: const TextTheme(bodyMedium: TextStyle(color: C.text)),
  // Бүх TextField-ийн нийтлэг загвар: хуудас бүрт InputDecoration-ийг давтахгүй.
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: C.card,
    hintStyle: TextStyle(color: C.muted, fontSize: 13.sp),
    errorStyle: TextStyle(fontSize: 11.sp),
    border: inputBorder(C.border),
    enabledBorder: inputBorder(C.border),
    focusedBorder: inputBorder(C.orange, 1.5),
    errorBorder: inputBorder(C.danger),
    focusedErrorBorder: inputBorder(C.danger, 1.5),
  ),
);

/// Талбарын нийтлэг хүрээ.
OutlineInputBorder inputBorder(
  Color c, [
  double width = 1,
  double radius = 16,
]) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(radius.r),
  borderSide: BorderSide(color: c, width: width),
);

TextStyle get titleStyle =>
    TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800, color: C.text);
