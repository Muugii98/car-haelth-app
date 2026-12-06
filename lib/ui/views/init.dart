import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/authentication/splash_ctrl.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Spacer(flex: 5),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 48.w),
            child: Image.asset('assets/images/logo.png'),
          ),
          SizedBox(height: 16.h),
          Text(
            'Машины сэлбэгийг хурдан ол',
            style: TextStyle(color: C.muted, fontSize: 13.sp),
          ),
          const Spacer(flex: 4),
          SizedBox(
            width: 28.r,
            height: 28.r,
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              color: C.orange,
            ),
          ),
          SizedBox(height: 48.h),
        ],
      ),
    ),
  );
}
