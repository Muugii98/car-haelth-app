import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/floating_bottom.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// `FloatingBottom` доод товч нь гар нээлттэй үед бичиж буй талбарыг
/// далдахгүйн тулд нуугдах ёстой.
void main() {
  Widget app() => ScreenUtilInit(
    designSize: const Size(428, 926),
    builder: (context, _) => MaterialApp(
      home: Scaffold(
        body: FloatingBottom(
          content: const SizedBox.expand(),
          button: const Text('Илгээх'),
        ),
      ),
    ),
  );

  testWidgets('гар нээгдэхэд товч нуугдаж, хаагдахад буцаж гарна', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    expect(find.text('Илгээх'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(find.text('Илгээх'), findsNothing);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('Илгээх'), findsOneWidget);
  });
}
