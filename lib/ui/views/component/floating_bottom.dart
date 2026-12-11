import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Агуулгын дээгүүр хөвөх үндсэн товч. Доод талд дэвсгэртэй зурвас байхгүй,
/// харин агуулга товчны ард зөөлөн бүдгэрнэ.
class FloatingBottom extends StatefulWidget {
  final Widget content;
  final Widget button;

  /// Агуулгын жагсаалт товчинд бүрхэгдэхгүйн тулд ListView-ийн доод зай.
  static double get contentPadding => 100.h;

  const FloatingBottom({
    super.key,
    required this.content,
    required this.button,
  });

  @override
  State<FloatingBottom> createState() => _FloatingBottomState();
}

class _FloatingBottomState extends State<FloatingBottom>
    with WidgetsBindingObserver {
  /// Гар (keyboard) нээлттэй эсэх.
  ///
  /// `MediaQuery.of(context).viewInsets`-ийг ашиглаж болохгүй: Scaffold нь
  /// `resizeToAvoidBottomInset` үед body-гийн MediaQuery-оос доод viewInsets-г
  /// хасдаг тул энд үргэлж 0 байна. Тиймээс View-ийн түүхий (raw) утгыг
  /// уншина. View нь insets өөрчлөгдөхөд rebuild дуудагдахгүй тул
  /// didChangeMetrics-ээр өөрсдөө шинэчилнэ.
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final typing = View.of(context).viewInsets.bottom > 0;
    if (typing != _typing) setState(() => _typing = typing);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    // Гар нээлттэй үед товч гарын яг дээр гарч, бичиж буй талбарыг далдалдаг
    // тул нууна; гараа хаахад (гадна товших/гүйлгэх) буцаж гарна.
    return Stack(
      children: [
        Positioned.fill(child: widget.content),
        if (!_typing) ...[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: 110.h + bottom,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), C.bg],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20.w,
            right: 20.w,
            bottom: bottom + 16.h,
            child: widget.button,
          ),
        ],
      ],
    );
  }
}
