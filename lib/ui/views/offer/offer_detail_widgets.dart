import 'package:car_health/core/utils/launch.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';

Future<void> _open(Uri uri) => openExternal(uri);

/// Дэлгүүрийн (нууцалсан) нэр, үнэлгээ, борлуулалтын тоо.
/// Утас backend-ээс ирэхгүй тул залгах товч баталгаажуулахаас өмнө харагдахгүй.
class OfferShopCard extends StatelessWidget {
  final Offer o;
  const OfferShopCard(this.o, {super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Row(
      children: [
        ShopLogo(o.logo, size: 68.r),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.shop,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Icon(
                    o.rating > 0 ? Iconsax.star1 : Iconsax.star,
                    color: C.orange,
                    size: 16.sp,
                  ),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Text(
                      o.rating > 0
                          ? '${o.rating} · ${o.ratingCount} үнэлгээ'
                          : 'Шинэ дэлгүүр · үнэлгээ байхгүй',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(Iconsax.bag_2, color: C.muted, size: 15.sp),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Text(
                      o.salesLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (o.phone.isNotEmpty) ...[
          SizedBox(width: 10.w),
          Material(
            color: C.orange.withValues(alpha: .14),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => callPhone(o.phone),
              child: Semantics(
                button: true,
                label: 'Дэлгүүр рүү залгах',
                child: SizedBox(
                  width: 46.r,
                  height: 46.r,
                  child: Icon(Iconsax.call, color: C.orange, size: 22.sp),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Саналын үнэ, төлөв/баталгааны шошго.
class OfferPriceCard extends StatelessWidget {
  final Offer o;
  const OfferPriceCard(this.o, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(20.r),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22.r),
      border: Border.all(color: C.orange.withValues(alpha: .6)),
      gradient: C.warmGradient,
      boxShadow: C.brandGlow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'САНАЛЫН ҮНЭ',
          style: TextStyle(color: C.muted, fontSize: 11.sp, letterSpacing: 1),
        ),
        SizedBox(height: 6.h),
        Text(
          money(o.price),
          style: TextStyle(
            color: C.orange,
            fontSize: 30.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (o.condition.isNotEmpty || o.warranty.isNotEmpty) ...[
          SizedBox(height: 14.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (o.condition.isNotEmpty) Tag(o.condition),
              if (o.warranty.isNotEmpty) Tag(o.warranty, accent: true),
            ],
          ),
        ],
      ],
    ),
  );
}

/// Дэлгүүрийн газрын зураг (эсвэл орлуулагч), хаяг, чиглэл авах товч.
/// Захиалга баталгаажсаны дараах шилжүүлгийн хуудсанд харагдана.
class ShopLocationCard extends StatelessWidget {
  final String name, address;
  final double? lat, lng;
  const ShopLocationCard({
    super.key,
    required this.name,
    this.address = '',
    this.lat,
    this.lng,
  });

  Future<void> _directions() => _open(
    Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
  );

  /// Координатгүй үед хаягаар Google Maps-аас хайна.
  Future<void> _searchAddress() => _open(
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address.isNotEmpty ? address : name,
    }),
  );

  @override
  Widget build(BuildContext context) {
    final hasMap = lat != null && lng != null;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            child: SizedBox(
              height: 190.h,
              width: double.infinity,
              child: hasMap ? _map() : _noMap(),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Iconsax.location, color: C.orange, size: 20.sp),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        address.isEmpty ? 'Хаяг оруулаагүй' : address,
                        style: TextStyle(fontSize: 13.sp, height: 1.4),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlineBtn(
                    hasMap ? 'Чиглэл авах' : 'Газрын зураг дээр хайх',
                    onPressed: () => hasMap ? _directions() : _searchAddress(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _map() {
    final point = LatLng(lat!, lng!);
    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 16,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
        onTap: (_, _) => _directions(),
      ),
      children: [
        TileLayer(urlTemplate: mapTileUrl, userAgentPackageName: mapUserAgent),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 48.r,
              height: 48.r,
              alignment: Alignment.topCenter,
              child: Icon(Iconsax.location5, color: C.orange, size: 42.sp),
            ),
          ],
        ),
      ],
    );
  }

  /// Дэлгүүр газрын зургийн байршил сонгоогүй үед харуулах орлуулагч.
  Widget _noMap() => Container(
    color: C.surface3,
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Iconsax.map_1, color: C.muted, size: 38.sp),
        SizedBox(height: 10.h),
        Text(
          'Дэлгүүр газрын зургийн байршил\nоруулаагүй байна',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.4),
        ),
      ],
    ),
  );
}
