import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';

/// Skeleton-ийн нэг shimmer анимаци. Доторх бүх [SkBlock] энэ ганц
/// controller-оор, нэг гэрлийн зурвастай синхрон гялалзана.
class SkShimmer extends StatefulWidget {
  const SkShimmer({super.key, required this.child});
  final Widget child;

  static _SkShimmerState? _of(BuildContext context) =>
      context.findAncestorStateOfType<_SkShimmerState>();

  @override
  State<SkShimmer> createState() => _SkShimmerState();
}

class _SkShimmerState extends State<SkShimmer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(vsync: this)
    ..repeat(min: -.5, max: 1.5, period: const Duration(milliseconds: 1200));

  Listenable get animation => _controller;

  /// Хар дэвсгэр, #151515 карт дээр харагдах shimmer өнгө.
  static const _colors = [
    Color(0xFF212121),
    C.surface2,
    Color(0xFF353535),
    C.surface2,
    Color(0xFF212121),
  ];
  static const _stops = [0.0, 0.2, 0.5, 0.8, 1.0];

  /// Энэ shimmer-ийн хүрээний координатад зурагдах градиент.
  LinearGradient get gradient => LinearGradient(
    colors: _colors,
    stops: _stops,
    begin: const Alignment(-1, -0.3),
    end: const Alignment(1, 0.3),
    transform: _Slide(_controller.value),
  );

  Size get size =>
      (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;

  Offset offsetOf(RenderBox box) =>
      box.localToGlobal(Offset.zero, ancestor: context.findRenderObject());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Slide extends GradientTransform {
  const _Slide(this.t);
  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}

/// Skeleton блок: дээд [SkShimmer]-ийн градиентыг өөрийн байрлалаар тасдаж
/// будна. Дээд shimmer байхгүй бол өөрөө нэгийг үүсгэнэ.
class SkBlock extends StatelessWidget {
  const SkBlock({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final shimmer = SkShimmer._of(context);
    if (shimmer == null) return SkShimmer(child: this);
    final shape = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
    return AnimatedBuilder(
      animation: shimmer.animation,
      builder: (context, child) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) {
          return Opacity(opacity: 0, child: child);
        }
        final full = shimmer.size;
        final offset = shimmer.offsetOf(box);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => shimmer.gradient.createShader(
            Rect.fromLTWH(-offset.dx, -offset.dy, full.width, full.height),
          ),
          child: child,
        );
      },
      child: shape,
    );
  }
}
