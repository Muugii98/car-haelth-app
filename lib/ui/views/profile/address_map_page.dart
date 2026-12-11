import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/utils/json.dart';

import 'dart:async';

import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:dio/dio.dart';
import 'package:car_health/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';

/// Газрын зургаас хүргэлтийн байршил сонгоно: голд тогтсон pin, зургийг хөдөлгөж
/// сонгоно. Хаягийг reverse geocoding-оор бөглөнө (засах боломжтой). [AddressPick] буцаана.
class AddressMapPage extends StatefulWidget {
  final double? lat, lng;
  final String initialAddress;

  /// Доод panel-ийн гарчиг (хүргэлтийн хаяг, дэлгүүрийн байршил г.м.).
  final String title;
  const AddressMapPage({
    super.key,
    this.lat,
    this.lng,
    this.initialAddress = '',
    this.title = 'Хүргэлтийн байршил',
  });

  @override
  State<AddressMapPage> createState() => _AddressMapPageState();
}

class _AddressMapPageState extends State<AddressMapPage> {
  static const _ulaanbaatar = LatLng(47.9187, 106.9178);

  static final _geocoding = Geocoding(locale: const Locale('mn', 'MN'));

  final _map = MapController();
  late final _address = TextEditingController(text: widget.initialAddress);
  late LatLng _center = (widget.lat != null && widget.lng != null)
      ? LatLng(widget.lat!, widget.lng!)
      : _ulaanbaatar;
  Timer? _debounce;
  bool _locating = false;
  bool _resolving = false;

  /// Хаягийг тодорхойлох хүсэлт бүрийн дугаар: удаан ирсэн хуучин хариуг хаяна.
  int _resolveSeq = 0;

  /// Хэрэглэгч хаягийг гараар бичсэн бол газрын зургаар дарж бичихгүй.
  bool _userEdited = false;

  /// Хоосон хаягаар баталгаажуулах гэж оролдсон эсэх (алдааг талбар дээр харуулна).
  bool _emptyError = false;

  @override
  void initState() {
    super.initState();
    if (widget.lat == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _goToMe(silent: true),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _address.dispose();
    _map.dispose();
    super.dispose();
  }

  void _onMove(MapCamera camera, bool hasGesture) {
    _center = camera.center;
    if (!hasGesture) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _resolve);
  }

  Future<void> _resolve() async {
    if (!mounted || _userEdited) return;
    final seq = ++_resolveSeq;
    bool stale() => !mounted || seq != _resolveSeq || _userEdited;
    setState(() => _resolving = true);
    String? resolved;
    try {
      final marks = await _geocoding.placemarkFromCoordinates(
        _center.latitude,
        _center.longitude,
      );
      // Аль нэг placemark-д хаягийн хэсгүүд байхгүй байж болох тул бүгдээс нь цуглуулна.
      final parts = <String>[];
      for (final p in marks) {
        for (final v in [
          p.street,
          p.thoroughfare,
          p.name,
          p.subLocality,
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
        ]) {
          final t = (v ?? '').trim();
          if (t.isNotEmpty && !parts.contains(t)) parts.add(t);
        }
        if (parts.length >= 4) break;
      }
      if (parts.isNotEmpty) resolved = parts.take(4).join(', ');
    } catch (e) {
      debugPrint('geocoding алдаа: $e');
    }
    if (!stale()) {
      resolved ??= await _nominatim(_center);
      if (!stale() && resolved != null) _address.text = resolved;
    }
    // Хамгийн сүүлийн хүсэлт л ачааллын тэмдгийг унтраана.
    if (mounted && seq == _resolveSeq) setState(() => _resolving = false);
  }

  /// Төхөөрөмжийн geocoder ажиллахгүй үед OpenStreetMap-аар нөөцлөнө.
  Future<String?> _nominatim(LatLng p) async {
    try {
      final res = await Dio().get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'jsonv2',
          'lat': p.latitude,
          'lon': p.longitude,
          'accept-language': 'mn',
        },
        options: Options(
          headers: {'User-Agent': mapUserAgent},
          receiveTimeout: const Duration(seconds: 8),
        ),
      );
      final name = '${jsonMap(res.data)['display_name'] ?? ''}'.trim();
      return name.isEmpty ? null : name.split(', ').take(4).join(', ');
    } catch (e) {
      debugPrint('nominatim алдаа: $e');
      return null;
    }
  }

  Future<void> _goToMe({bool silent = false}) async {
    if (!mounted) return;
    // "Миний байршил" товчийг дарсан бол хаягийг дахин автоматаар бөглөнө.
    if (!silent) _userEdited = false;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!silent) Get.snackbar('Байршил', 'Байршлын үйлчилгээгээ асаана уу');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (!silent) {
          Get.snackbar('Байршил', 'Байршил авах эрхийг зөвшөөрнө үү');
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      _center = LatLng(pos.latitude, pos.longitude);
      _map.move(_center, 17);
      await _resolve();
    } catch (_) {
      if (!silent) Get.snackbar('Байршил', 'Байршил олдсонгүй');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _confirm() {
    final text = _address.text.trim();
    if (text.isEmpty) {
      setState(() => _emptyError = true);
      return;
    }
    popRoute(AddressPick(_center.latitude, _center.longitude, text));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: widget.lat != null ? 17 : 14,
            interactionOptions: const InteractionOptions(
              flags: ~InteractiveFlag.rotate,
            ),
            onMapReady: () {
              if (_address.text.isEmpty) _resolve();
            },
            onPositionChanged: _onMove,
          ),
          children: [
            TileLayer(
              urlTemplate: mapTileUrl,
              userAgentPackageName: mapUserAgent,
            ),
          ],
        ),
        // Голд тогтсон pin (зургийг хөдөлгөхөд pin-ийн үзүүр төвд үлдэнэ).
        IgnorePointer(
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 44.r),
              child: Icon(Iconsax.location5, color: C.orange, size: 48.sp),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12.h,
          left: 16.w,
          child: _circle(Icons.arrow_back_rounded, popRoute, label: 'Буцах'),
        ),
        // GPS товч panel-ийн яг дээр: panel өндөр (алдаа, гар) өөрчлөгдсөн ч
        // хаагдахгүй.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: EdgeInsets.only(right: 16.w, bottom: 12.h),
                child: _circle(
                  Iconsax.gps,
                  _locating ? null : _goToMe,
                  label: 'Миний байршил',
                  loading: _locating,
                ),
              ),
              _panel(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _circle(
    IconData icon,
    VoidCallback? onTap, {
    bool loading = false,
    required String label,
  }) => Semantics(
    button: true,
    label: label,
    child: _circleBody(icon, onTap, loading: loading),
  );

  Widget _circleBody(
    IconData icon,
    VoidCallback? onTap, {
    bool loading = false,
  }) => Material(
    color: C.card,
    shape: CircleBorder(side: const BorderSide(color: C.border)),
    elevation: 4,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 46.r,
        height: 46.r,
        child: loading
            ? Padding(
                padding: EdgeInsets.all(13.r),
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: C.orange,
                ),
              )
            : Icon(icon, color: C.text, size: 22.sp),
      ),
    ),
  );

  Widget _panel() => Container(
    padding: EdgeInsets.fromLTRB(
      20.w,
      10.h,
      20.w,
      MediaQuery.of(context).viewInsets.bottom + 14.h,
    ),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      border: const Border(top: BorderSide(color: C.border)),
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: const SheetHandle()),
          SizedBox(height: 16.h),
          Text(
            widget.title,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4.h),
          Text(
            'Газрын зургийг хөдөлгөж тэмдэглэгээг хүссэн цэгтээ тавина уу',
            style: TextStyle(color: C.muted, fontSize: 12.sp),
          ),
          SizedBox(height: 14.h),
          TextField(
            controller: _address,
            onChanged: (_) {
              _userEdited = true;
              if (_emptyError) setState(() => _emptyError = false);
            },
            maxLines: 2,
            minLines: 1,
            style: TextStyle(fontSize: 13.sp),
            decoration: InputDecoration(
              hintText: _resolving ? 'Хаяг хайж байна...' : 'Хаягаа бичнэ үү',
              hintStyle: TextStyle(color: C.muted, fontSize: 13.sp),
              prefixIcon: Icon(Iconsax.location, color: C.orange, size: 20.sp),
              filled: true,
              fillColor: C.bg,
              enabledBorder: inputBorder(C.border),
              focusedBorder: inputBorder(C.orange, 1.5),
              errorText: _emptyError ? 'Хаягаа оруулна уу' : null,
            ),
          ),
          SizedBox(height: 14.h),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton('Байршил сонгох', onPressed: _confirm),
          ),
        ],
      ),
    ),
  );
}
