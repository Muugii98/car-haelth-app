import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(428, 926),
    minTextAdapt: false,
    splitScreenMode: true,
    builder: (context, child) => SkeletonTheme(
      themeMode: ThemeMode.dark,
      // Хар дэвсгэр, #151515 картан дээр харагдах shimmer өнгө.
      darkShimmerGradient: const LinearGradient(
        colors: [
          Color(0xFF212121),
          Color(0xFF2A2A2A),
          Color(0xFF353535),
          Color(0xFF2A2A2A),
          Color(0xFF212121),
        ],
        stops: [0.0, 0.2, 0.5, 0.8, 1],
        begin: Alignment(-2.4, -0.2),
        end: Alignment(2.4, 0.2),
        tileMode: TileMode.clamp,
      ),
      child: GetMaterialApp(
        title: 'Авто Сэлбэг',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        initialRoute: '/',
        getPages: AppRouter.routes,
      ),
    ),
  );
}
