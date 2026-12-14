import 'package:car_health/material.dart';

String baseUrl = 'http://car-health.mn';

/// Газрын зургийн tile. Google-ийн `mt1` нь албан бус endpoint тул production-д лицензтэй
/// үйлчилгээ (Google Maps Platform, Mapbox гэх мэт)-ээр солихдоо ЗӨВХӨН энд өөрчилнө.
const mapTileUrl = 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';
const mapUserAgent = 'mn.carhealth.app';

/// Нийтийн хууль эрх зүйн хуудсууд. Сайт HTTPS-тэй болбол энд солино.
/// Google Play-ийн «Бүртгэл устгах» линк. Play Console-д энэ хаягийг өгнө.
const accountDeleteUrl = 'http://car-health.mn/account-delete';
const termsUrl = 'http://car-health.mn/terms';
const privacyUrl = 'http://car-health.mn/privacy';

class C {
  static const bg = Color(0xFF000000);
  static const card = Color(0xFF151515);
  static const border = Color(0xFF262626);
  static const orange = Color(0xFFFD6100);
  static const orangeDark = Color(0xFF3D2218);

  /// [orangeDark] дэвсгэртэй чипний хүрээ.
  static const orangeBorder = Color(0xFF5A3322);
  static const text = Colors.white;
  static const muted = Color(0xFF9A9A9A);

  /// Хоёрдогч гадаргуу (chip, идэвхгүй товч) болон гүн гадаргуу.
  static const surface2 = Color(0xFF2A2A2A);
  static const surface3 = Color(0xFF1C1C1C);

  /// Dialog гадаргуу — хар дэвсгэр болон картаас ялгарах.
  static const dialog = Color(0xFF242424);
  static const dialogBorder = Color(0xFF3A3A3A);

  /// Хамгийн гүн гадаргуу (градиентын доод өнгө).
  static const surface4 = Color(0xFF121212);

  /// Зургийн дээрх бараан бүрхүүл ("+3" гэх мэт).
  static const scrim = Color(0x8A000000);

  /// Төлөвийн өнгө: алдаа/устгах, амжилт.
  static const danger = Color(0xFFFF5C5C);
  static const success = Color(0xFF2ECC71);

  /// Улбар шар градиент дээрх текст/икон.
  static const onBrand = Colors.black;

  /// Онцолсон картын бүдэг дулаан градиент (үнийн карт, ангиллын дүрс).
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A2515), Color(0xFF2A1810)],
  );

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

/// Дарах талбайн хамгийн бага хэмжээ (Apple HIG / Material: 44–48px).
const double minTapSize = 44;

/// `.h` / `.r`-ээр тооцсон хэмжээг жижиг дэлгэцэнд [minTapSize]-аас багасгахгүй.
double tapSize(double v) => v < minTapSize ? minTapSize : v;
