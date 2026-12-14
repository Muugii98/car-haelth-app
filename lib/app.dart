import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/router.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

double _fontSize(num size, ScreenUtil su) {
  final scaled = size * su.scaleWidth;
  final floor = size < 12 ? size.toDouble() : 12.0;
  return scaled < floor ? floor : scaled;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(428, 926),
    minTextAdapt: true,
    // Нарийн дэлгэцэнд (360px) текст хэт жижгэрэхээс сэргийлнэ: дизайнаас томруулж
    // болно, харин 12-оос доош (жижиг дизайны хэмжээнд бол өөрөөсөө доош) буухгүй.
    fontSizeResolver: _fontSize,
    splitScreenMode: true,
    builder: (context, child) => GetMaterialApp(
      title: 'Авто Сэлбэг',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/',
      getPages: AppRouter.routes,
      unknownRoute: AppRouter.unknown,
      // Талбараас гадуур дарахад гар (keyboard) хаагдана: iOS-ийн тоон гар болон
      // олон мөртэй талбарт "Done" товч байхгүй тул доорх товчнууд далдлагдахгүй.
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        );
      },
      // DatePicker, системийн dialog-ууд монголоор.
      locale: const Locale('mn', 'MN'),
      fallbackLocale: const Locale('mn', 'MN'),
      supportedLocales: const [Locale('mn', 'MN')],
      // GetMaterialApp хуучин material-ийг ашигладаг тул түүний delegate-уудыг
      // хэрэглэнэ (lib/material.dart-ийн тайлбарыг үз).
      // ignore: deprecated_member_use
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    ),
  );
}
