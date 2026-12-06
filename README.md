# Car Health (`car_health`)

Машины сэлбэгийн хүсэлт илгээж, дэлгүүрүүдээс үнийн санал авах Flutter апп.
Хэрэглэгч (role 2), дэлгүүр (3), засварын газар (5) гэсэн дүрүүдтэй.

## Шаардлага

- Flutter 3.50+ (Dart 3.14+)
- Android Studio / Xcode, Android SDK

## Ажиллуулах

```bash
flutter pub get
flutter run
```

## Шалгах

```bash
flutter analyze
flutter test
```

## Backend

`lib/core/constants/values.dart` доторх `baseUrl` (одоогоор `http://car-health.mn`).
Сүлжээний давхарга: `lib/core/utils/network_util.dart` (Dio).

## Бүтэц

```
lib/
  core/
    constants/    тогтмол утга, theme, дүр (roles), машины каталог
    controllers/  GetX controller-ууд (feature-ээр)
    models/       өгөгдлийн моделиуд
    utils/        network util (Dio), api cache, dialog, route guard, json/money/time helper
  ui/
    views/        дэлгэцүүд (feature-ээр); home-menu/ таб хуудсууд,
                  component/ дундын widget-ууд
    skeletons/    ачааллын skeleton/shimmer
  router.dart     route-ууд ба хандах эрх (AuthGuard)
  app.dart, main.dart
test/             unit/widget тестүүд
```

## Хийгдэх (мэдэгдэж буй)

- HTTPS руу шилжих (одоо cleartext HTTP)
- Бүртгэл бодитоор устгах API
- Release signing (одоо debug key-ээр гарын үсэг зурдаг)
- Төлбөр / хэтэвч цэнэглэх хэсэг (`TODO(top-up)`)
