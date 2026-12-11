import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  testWidgets(
    'snackbar харагдаж байхад popRoute sheet-ийг хааж, утга буцаана',
    (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

      String? result;
      final sheet = Get.bottomSheet<String>(
        const SizedBox(height: 100, child: Text('sheet')),
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      expect(find.text('sheet'), findsOneWidget);

      Get.snackbar('Гарчиг', 'Мессеж');
      await tester.pump();
      expect(Get.isSnackbarOpen, isTrue);

      popRoute('ok');
      await tester.pumpAndSettle();
      await sheet;

      expect(find.text('sheet'), findsNothing);
      expect(result, 'ok');

      // Snackbar-ийн timer дуусах хүртэл.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('popRoute эхний хуудсыг хаахгүй', (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: Text('нүүр'))),
    );
    popRoute();
    await tester.pumpAndSettle();
    expect(find.text('нүүр'), findsOneWidget);
  });
}
