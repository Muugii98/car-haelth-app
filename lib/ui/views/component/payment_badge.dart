import 'package:car_health/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Төлбөрийн хэлбэрийн logo: [asset] (svg эсвэл png) байвал зураг, үгүй бол [symbol] тэмдэгт.
class PaymentBadge extends StatelessWidget {
  final String symbol;
  final String? asset;
  final double size;
  const PaymentBadge(this.symbol, {super.key, this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    final a = asset;
    final Widget child;
    if (a == null) {
      child = Text(
        symbol,
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: size * .34,
        ),
      );
    } else if (a.endsWith('.svg')) {
      child = SvgPicture.asset(a, width: size * .56, height: size * .56);
    } else {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(size * .18),
        child: Image.asset(a, width: size * .68, height: size * .68),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: child,
    );
  }
}
