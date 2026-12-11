import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Зургийг бүтэн дэлгэцээр харна: хуруугаар томруулж/жижигрүүлж, хажуу тийш гүйлгэнэ.
class PhotoViewerPage extends StatefulWidget {
  final List<String> photos;
  final int initial;
  const PhotoViewerPage({super.key, required this.photos, this.initial = 0});

  static void open(List<String> photos, int index) => Get.to(
    () => PhotoViewerPage(photos: photos, initial: index),
    fullscreenDialog: true,
    transition: Transition.fade,
  );

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late final _page = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  /// Томруулсан үед PageView хуудас эргүүлэхгүй: хажуу тийш чирэхэд зураг гүйнэ.
  bool _zoomed = false;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        PageView.builder(
          controller: _page,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => _ZoomablePhoto(
            widget.photos[i],
            onZoomChanged: (z) {
              if (z != _zoomed) setState(() => _zoomed = z);
            },
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12.h,
          left: 16.w,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Хаах',
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: popRoute,
            ),
          ),
        ),
        if (widget.photos.length > 1)
          Positioned(
            top: MediaQuery.of(context).padding.top + 22.h,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '${_index + 1} / ${widget.photos.length}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Нэг зураг: хуруугаар эсвэл давхар товшиж томруулна, томруулсан үед чирж гүйлгэнэ.
class _ZoomablePhoto extends StatefulWidget {
  final String path;
  final ValueChanged<bool> onZoomChanged;
  const _ZoomablePhoto(this.path, {required this.onZoomChanged});

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _ctrl = TransformationController();
  TapDownDetails? _tap;

  bool get _zoomed => _ctrl.value.getMaxScaleOnAxis() > 1.01;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _notify() => widget.onZoomChanged(_zoomed);

  /// Давхар товшилт: томруулсан бол буцаана, үгүй бол товшсон цэгт 2.5 дахин.
  void _toggleZoom() {
    if (_zoomed) {
      _ctrl.value = Matrix4.identity();
    } else {
      final p = _tap?.localPosition ?? Offset.zero;
      const s = 2.5;
      _ctrl.value = Matrix4.identity()
        ..translateByDouble(-p.dx * (s - 1), -p.dy * (s - 1), 0, 1)
        ..scaleByDouble(s, s, 1, 1);
    }
    _notify();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTapDown: (d) => _tap = d,
    onDoubleTap: _toggleZoom,
    child: InteractiveViewer(
      transformationController: _ctrl,
      minScale: 1,
      maxScale: 5,
      onInteractionEnd: (_) => _notify(),
      child: Center(
        child: PhotoImage(
          widget.path,
          width: double.infinity,
          fit: BoxFit.contain,
        ),
      ),
    ),
  );
}
