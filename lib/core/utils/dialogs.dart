/// Хэрэглэгчид мэдэгдэх нийтлэг dialog-ууд (амжилт/алдаа, баталгаажуулалт, loading).
/// Controller-ууд UI хуудас импортлохгүйгээр эндээс дуудна.
library;

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:car_health/core/utils/network_util.dart';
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
  // Session дууссаны улмаас бүтэлгүйтсэн үйлдлийн алдааг login дэлгэц дээр
  // харуулахгүй ("Нэвтрэх хугацаа дууссан" мессеж аль хэдийн гарсан).
  if (!success && NetworkUtil.sessionJustExpired) return;
  final color = success ? C.success : C.danger;
  await Get.dialog(
    PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Container(
          padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 20.h),
          decoration: BoxDecoration(
            color: C.dialog,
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
                child: _DialogButton(buttonLabel, onPressed: popRoute),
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

/// Дээд талын route-ийг (хуудас, sheet, dialog) хаана.
///
/// `Get.back()`-ийг орлоно: GetX 4-т snackbar харагдаж байх үед `Get.back()`
/// route-ийг биш зөвхөн snackbar-ийг хаадаг тул sheet/хуудас нээлттэй үлдэж,
/// буцаах утга алга болдог байсан.
void popRoute<T extends Object?>([T? result]) {
  final nav = Get.key.currentState;
  if (nav != null && nav.canPop()) nav.pop<T>(result);
}

/// Одоо нээлттэй loading overlay (байхгүй бол null).
Route<void>? _loadingRoute;

/// Хүлээлтийн (loading) overlay. [hideLoading]-оор хаана.
/// Аль хэдийн нээлттэй бол дахин нээхгүй.
void showLoading() {
  if (_loadingRoute?.isActive ?? false) return;
  final nav = Get.key.currentState;
  final ctx = Get.overlayContext ?? Get.context;
  if (nav == null || ctx == null) return;
  final route = DialogRoute<void>(
    context: ctx,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: .6),
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: Container(
          width: 76.r,
          height: 76.r,
          decoration: BoxDecoration(
            color: C.dialog,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: C.dialogBorder),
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
  );
  _loadingRoute = route;
  nav.push(route);
}

/// Зөвхөн [showLoading]-ийн нээсэн overlay-г хаана: дээр нь өөр dialog/sheet
/// нээгдсэн ч, эсвэл loading аль хэдийн хаагдсан ч бусад route-д хүрэхгүй.
void hideLoading() {
  final route = _loadingRoute;
  _loadingRoute = null;
  if (route == null || !route.isActive) return;
  route.navigator?.removeRoute(route);
}

/// [task]-ийг loading overlay-тэй гүйцэтгэнэ; алдаа гарсан ч overlay хаагдана.
Future<T> runWithLoading<T>(Future<T> Function() task) async {
  showLoading();
  try {
    return await task();
  } finally {
    hideLoading();
  }
}

/// Баталгаажуулах dialog ("Устгах уу?" гэх мэт). Зөвшөөрвөл true.
Future<bool> confirmDialog({
  required String title,
  String? message,
  String confirmLabel = 'Тийм',
  String cancelLabel = 'Болих',
  bool danger = false,
}) async {
  final ok = await Get.dialog<bool>(
    AlertDialog(
      backgroundColor: C.dialog,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black,
      elevation: 24,
      insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26.r),
        side: const BorderSide(color: C.dialogBorder),
      ),
      title: Text(title),
      content: message == null
          ? null
          : Text(message, style: const TextStyle(color: C.muted)),
      actions: [
        TextButton(
          onPressed: () => popRoute(false),
          child: Text(cancelLabel, style: const TextStyle(color: C.muted)),
        ),
        TextButton(
          onPressed: () => popRoute(true),
          child: Text(
            confirmLabel,
            style: TextStyle(color: danger ? C.danger : C.orange),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Dialog доторх үндсэн товч (PrimaryButton-ийн хялбар хувилбар; UI давхаргаас
/// хамааралгүй байхын тулд энд тусад нь).
class _DialogButton extends StatelessWidget {
  const _DialogButton(this.label, {required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: C.brandGradient,
        boxShadow: C.brandGlow,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: C.onBrand,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}
