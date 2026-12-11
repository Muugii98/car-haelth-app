import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/controllers/reminder/reminders_ctrl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppController app;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.put(NetworkUtil());
    app = Get.put(AppController());
  });

  tearDown(Get.reset);

  Future<RemindersController> open(String phone) async {
    app.login(phone: phone, name: 'Тест');
    await Get.delete<RemindersController>(force: true);
    final c = Get.put(RemindersController());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return c;
  }

  test('сануулга хэрэглэгч бүрт тусдаа', () async {
    final a = await open('11111111');
    await a.add('Тос солих', DateTime(2027));
    expect(a.items, hasLength(1));

    final b = await open('22222222');
    expect(b.items, isEmpty);

    final a2 = await open('11111111');
    expect(a2.items.single.title, 'Тос солих');
  });

  test('хуучин нийтлэг сануулгыг зөвхөн сэргээгдсэн хэрэглэгч авна', () async {
    SharedPreferences.setMockInitialValues({
      'reminders': '[{"id":1,"title":"Даатгал","due":"2027-01-01T00:00:00.000","car":""}]',
    });
    // Өөр хэрэглэгч анх нээхэд хуучныг авахгүй.
    final other = await open('22222222');
    expect(other.items, isEmpty);

    await RemindersController.claimLegacy('11111111');
    final a = await open('11111111');
    expect(a.items.single.title, 'Даатгал');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('reminders'), isNull);
  });
}
