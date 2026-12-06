import 'dart:io';

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:car_health/material.dart';
import 'package:iconsax/iconsax.dart';

/// Серверийн зураг ("/uploads/x.jpg" → baseUrl-тэй залгана, эсвэл бүтэн URL) эсвэл
/// local файлын замаар зураг харуулна.
class PhotoImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  const PhotoImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  int? _cacheWidth(BuildContext context) {
    final w = width;
    if (w == null || !w.isFinite) return null;
    return (w * MediaQuery.devicePixelRatioOf(context)).round();
  }

  @override
  Widget build(BuildContext context) => isRemote(path)
      ? CachedNetworkImage(
          imageUrl: path.startsWith('http') ? path : baseUrl + path,
          width: width,
          height: height,
          fit: fit,
          // Дэлгэцэнд харагдах хэмжээгээр decode хийж санах ойг хэмнэнэ.
          memCacheWidth: _cacheWidth(context),
          fadeInDuration: const Duration(milliseconds: 150),
          placeholder: (_, _) => Container(color: C.surface3),
          errorWidget: (_, _, _) => _broken(),
        )
      : Image.file(
          File(path),
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _broken(),
        );

  /// Зураг ачаалагдаагүй (эвдэрсэн URL, устсан түр файл) үеийн орлуулагч.
  Widget _broken() => Container(
    width: width,
    height: height,
    color: C.surface3,
    alignment: Alignment.center,
    child: const Icon(Iconsax.gallery_slash, color: C.muted),
  );
}
