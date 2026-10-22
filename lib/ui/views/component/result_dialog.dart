import 'package:car_health/core/constants/values.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Амжилт / алдааны dialog. Дарж хаахад [onClose] дуудагдана.
Future<void> showResultDialog({
  required bool success,
  required String title,
  String? message,
  String buttonLabel = 'Ойлголоо',
  VoidCallback? onClose,
}) async {
  final color = success ? const Color(0xFF2ECC71) : const Color(0xFFFF5C5C);
  await Get.dialog(
    PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Container(
          padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 20.h),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(26.r),
            border: Border.all(color: color.withValues(alpha: .35)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .22),
                blurRadius: 36,
                spreadRadius: -6,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .5, end: 1),
                duration: const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 84.r,
                  height: 84.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: .10),
                    border: Border.all(color: color.withValues(alpha: .25)),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 60.r,
                    height: 60.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: .5),
                          blurRadius: 18,
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                    child: Icon(
                      success ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white,
                      size: 34.r,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              if (message != null) ...[
                SizedBox(height: 8.h),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 13.sp,
                    height: 1.45,
                  ),
                ),
              ],
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(buttonLabel, onPressed: Get.back),
              ),
            ],
          ),
        ),
      ),
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: .7),
  );
  onClose?.call();
}

/// Хүлээлтийн (loading) overlay. [hideLoading]-оор хаана.
void showLoading() {
  if (Get.isDialogOpen ?? false) return;
  Get.dialog(
    PopScope(
      canPop: false,
      child: Center(
        child: Container(
          width: 76.r,
          height: 76.r,
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: C.border),
            boxShadow: C.brandGlow,
          ),
          alignment: Alignment.center,
          child: SizedBox(
            width: 30.r,
            height: 30.r,
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              color: C.orange,
            ),
          ),
        ),
      ),
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: .6),
  );
}

void hideLoading() {
  if (Get.isDialogOpen ?? false) Get.back();
}
