import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:flutter/material.dart';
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
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: PhotoImage(
                widget.photos[i],
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12.h,
          left: 16.w,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: Get.back,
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
