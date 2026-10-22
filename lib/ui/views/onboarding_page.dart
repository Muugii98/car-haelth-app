import 'package:car_health/core/constants/values.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Анх нээхэд нэг удаа харуулах танилцуулга.
class Onboarding {
  static const _key = 'onboarded';

  static Future<bool> seen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      return true; // уншиж чадахгүй бол хэрэглэгчийг гацаахгүй
    }
  }

  static Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {}
  }
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    (
      Iconsax.car,
      'Машинаа бүртгүүл',
      'Гаражид машинаа нэмбэл зөвхөн таны машинд тохирох сэлбэг харагдана.',
    ),
    (
      Iconsax.message_text,
      'Хүсэлт илгээ',
      'Хэрэгтэй сэлбэг, засвараа бичээд зургийг нь хавсарга. Дэлгүүрүүд үнийн санал ирүүлнэ.',
    ),
    (
      Iconsax.receipt_2,
      'Харьцуулж сонго',
      'Үнэ, үнэлгээ, баталгааг харьцуулж, хамгийн тохиромжтойг нь сонгоод захиалаарай.',
    ),
  ];

  final _page = PageController();
  int _i = 0;

  bool get _last => _i == _slides.length - 1;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await Onboarding.markSeen();
    Get.offAllNamed('/login');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _finish,
              child: Text(
                'Алгасах',
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _page,
              onPageChanged: (v) => setState(() => _i = v),
              children: [
                for (final s in _slides)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 110.r,
                          height: 110.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: C.orangeDark,
                            border: Border.all(
                              color: C.orange.withValues(alpha: .4),
                            ),
                          ),
                          child: Icon(s.$1, color: C.orange, size: 48.sp),
                        ),
                        SizedBox(height: 32.h),
                        Text(
                          s.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          s.$3,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: C.muted,
                            fontSize: 14.sp,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var k = 0; k < _slides.length; k++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: k == _i ? 22.w : 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: k == _i ? C.orange : C.border,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                _last ? 'Эхлэх' : 'Үргэлжлүүлэх',
                height: 50.h,
                onPressed: _last
                    ? _finish
                    : () => _page.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
