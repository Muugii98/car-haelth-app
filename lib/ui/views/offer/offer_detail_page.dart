import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/component/shop_logo.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// Үнийн саналын дэлгэрэнгүй: дэлгүүр, үнэ, нөхцөл, зураг, байршил (газрын зураг).
/// Arguments: [Offer].
class OfferDetailPage extends StatelessWidget {
  const OfferDetailPage({super.key});

  Future<void> _open(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<void> _directions(Offer o) => _open(
    Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${o.lat},${o.lng}',
    ),
  );

  /// Координатгүй үед хаягаар Google Maps-аас хайна.
  Future<void> _searchAddress(Offer o) => _open(
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': o.address.isNotEmpty ? o.address : o.shop,
    }),
  );

  @override
  Widget build(BuildContext context) {
    final o = Get.arguments as Offer;
    final ctrl = Get.find<OffersController>();
    return Scaffold(
      appBar: BackHeader(o.shop, eyebrow: 'Саналын дэлгэрэнгүй'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          _shopCard(o),
          SizedBox(height: 14.h),
          _priceCard(o),
          _title('Саналын мэдээлэл'),
          AppCard(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                if (ctrl.title.isNotEmpty) ...[
                  _row(Iconsax.box, 'Сэлбэг', ctrl.title),
                  _divider(),
                ],
                if (ctrl.car.isNotEmpty) ...[
                  _row(Iconsax.car, 'Машин', ctrl.car),
                  _divider(),
                ],
                _row(
                  Iconsax.setting_2,
                  'Төлөв',
                  o.condition.isEmpty ? '—' : o.condition,
                ),
                _divider(),
                _row(
                  Iconsax.shield_tick,
                  'Баталгаа',
                  o.warranty.isEmpty ? 'Баталгаагүй' : o.warranty,
                ),
                if (o.age.isNotEmpty) ...[
                  _divider(),
                  _row(Iconsax.clock, 'Ирсэн', o.age),
                ],
              ],
            ),
          ),
          if (o.note.isNotEmpty) ...[
            _title('Дэлгүүрийн тайлбар'),
            AppCard(
              padding: EdgeInsets.all(18.r),
              child: Text(
                o.note,
                style: TextStyle(fontSize: 13.sp, height: 1.5),
              ),
            ),
          ],
          if (o.images.isNotEmpty) ...[
            _title('Барааны зураг (${o.images.length})'),
            _gallery(o),
          ],
          _title('Дэлгүүрийн байршил'),
          _location(o),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
          decoration: const BoxDecoration(
            color: C.card,
            border: Border(top: BorderSide(color: C.border)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Саналын үнэ',
                      style: TextStyle(color: C.muted, fontSize: 11.sp),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      money(o.price),
                      style: TextStyle(
                        color: C.orange,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: PrimaryButton('Сонгох', onPressed: () => ctrl.choose(o)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(
    padding: EdgeInsets.only(top: 24.h, bottom: 12.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
    ),
  );

  Widget _divider() => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: const Divider(height: 1, color: C.border),
  );

  Widget _row(IconData icon, String k, String v) => Row(
    children: [
      Icon(icon, color: C.orange, size: 20.sp),
      SizedBox(width: 12.w),
      Text(
        k,
        style: TextStyle(color: C.muted, fontSize: 13.sp),
      ),
      SizedBox(width: 16.w),
      Expanded(
        child: Text(
          v,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  Widget _shopCard(Offer o) => AppCard(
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
              if (o.district.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Iconsax.location, color: C.muted, size: 15.sp),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: Text(
                        o.district,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: C.muted, fontSize: 12.sp),
                      ),
                    ),
                  ],
                ),
              ],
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
              onTap: () => _open(Uri(scheme: 'tel', path: o.phone)),
              child: SizedBox(
                width: 46.r,
                height: 46.r,
                child: Icon(Iconsax.call, color: C.orange, size: 22.sp),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _priceCard(Offer o) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(20.r),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22.r),
      border: Border.all(color: C.orange.withValues(alpha: .6)),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A2515), Color(0xFF2A1810)],
      ),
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

  Widget _gallery(Offer o) => SizedBox(
    height: 104.r,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: o.images.length,
      separatorBuilder: (_, _) => SizedBox(width: 10.w),
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => PhotoViewerPage.open(o.images, i),
        child: Container(
          width: 104.r,
          height: 104.r,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: C.border),
          ),
          child: PhotoImage(o.images[i], width: 104.r, height: 104.r),
        ),
      ),
    ),
  );

  Widget _location(Offer o) {
    final hasMap = o.lat != null && o.lng != null;
    final address = o.address.isNotEmpty
        ? o.address
        : (o.district.isNotEmpty ? o.district : '');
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
              child: hasMap ? _map(o) : _noMap(),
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
                    onPressed: () =>
                        hasMap ? _directions(o) : _searchAddress(o),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _map(Offer o) {
    final point = LatLng(o.lat!, o.lng!);
    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 16,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
        onTap: (_, _) => _directions(o),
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
    color: const Color(0xFF1C1C1C),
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
