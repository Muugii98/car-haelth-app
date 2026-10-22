import 'package:flutter/material.dart';

String baseUrl = 'http://car-health.mn';

/// Газрын зургийн tile. Google-ийн `mt1` нь албан бус endpoint тул production-д лицензтэй
/// үйлчилгээ (Google Maps Platform, Mapbox гэх мэт)-ээр солихдоо ЗӨВХӨН энд өөрчилнө.
const mapTileUrl = 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';
const mapUserAgent = 'mn.carhealth.car_health';

class C {
  static const bg = Color(0xFF000000);
  static const card = Color(0xFF151515);
  static const border = Color(0xFF262626);
  static const orange = Color(0xFFFD6100);
  static const orangeDark = Color(0xFF3D2218);
  static const text = Colors.white;
  static const muted = Color(0xFF9A9A9A);

  /// Үндсэн товчны градиент (улбар шар) болон гэрэлтэх сүүдэр.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A2B), Color(0xFFFD6100), Color(0xFFE04E00)],
  );
  static const brandGlow = [
    BoxShadow(
      color: Color(0x55FD6100),
      blurRadius: 18,
      spreadRadius: -4,
      offset: Offset(0, 8),
    ),
  ];
}
