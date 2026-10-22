import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/upload.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Дэлгүүрийн logo: серверийн зураг ("/uploads/..." эсвэл http...) эсвэл asset. Алдаатай бол дэлгүүрийн дүрс.
class ShopLogo extends StatelessWidget {
  final String asset;
  final double size;
  const ShopLogo(this.asset, {super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      color: const Color(0xFF262626),
      child: Icon(Iconsax.shop, color: C.muted, size: 24.sp),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * .25),
      child: asset.isEmpty
          ? fallback
          : isRemote(asset)
          ? CachedNetworkImage(
              imageUrl: asset.startsWith('http') ? asset : baseUrl + asset,
              width: size,
              height: size,
              fit: BoxFit.cover,
              memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            )
          : Image.asset(
              asset,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
