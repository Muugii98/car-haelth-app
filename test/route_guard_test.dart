import 'package:car_health/core/controllers/app_controller.dart';
import 'package:car_health/core/utils/route_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppController app;

  setUp(() {
    Get.put(NetworkUtil());
    app = Get.put(AppController());
  });

  tearDown(Get.reset);

  /// [access] хуудас руу ороход хаашаа шилжүүлэх (null = зөвшөөрнө).
  String? redirect(RouteAccess access) =>
      AuthGuard(access).redirect('/test')?.name;

  void signIn(int role) {
    app.role = role;
    app.login(phone: '99112233', name: 'Тест');
  }

  test('нэвтрээгүй: зөвхөн public хуудас', () {
    expect(redirect(RouteAccess.public), isNull);
    expect(redirect(RouteAccess.any), '/login');
    expect(redirect(RouteAccess.user), '/login');
    expect(redirect(RouteAccess.shop), '/login');
  });

  test('энгийн хэрэглэгч: дэлгүүрийн хуудас руу орохгүй', () {
    signIn(AppController.roleUser);
    expect(redirect(RouteAccess.public), isNull);
    expect(redirect(RouteAccess.any), isNull);
    expect(redirect(RouteAccess.user), isNull);
    expect(redirect(RouteAccess.shop), '/main');
  });

  test('дэлгүүр: хэрэглэгчийн хуудас руу орохгүй', () {
    signIn(AppController.roleShop);
    expect(redirect(RouteAccess.any), isNull);
    expect(redirect(RouteAccess.shop), isNull);
    expect(redirect(RouteAccess.user), '/shop-dashboard');
  });

  test('засварын газар: дэлгүүртэй ижил эрх', () {
    signIn(AppController.roleRepair);
    expect(redirect(RouteAccess.shop), isNull);
    expect(redirect(RouteAccess.user), '/shop-dashboard');
  });

  test('үл мэдэгдэх эрх (жишээ нь admin): хаана ч орохгүй', () {
    signIn(1);
    expect(redirect(RouteAccess.any), '/login');
    expect(redirect(RouteAccess.user), '/login');
    expect(redirect(RouteAccess.shop), '/login');
  });
}
