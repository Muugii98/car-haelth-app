import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'values.dart';

ThemeData buildTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: C.bg,
  colorScheme: const ColorScheme.dark(primary: C.orange, surface: C.card),
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    backgroundColor: C.bg,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  textTheme: const TextTheme(bodyMedium: TextStyle(color: C.text)),
);

TextStyle get titleStyle => TextStyle(
  fontSize: 15.sp,
  fontWeight: FontWeight.w800,
  fontStyle: FontStyle.italic,
  color: C.text,
);
