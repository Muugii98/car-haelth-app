import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/core/controllers/authentication/register_ctrl.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// /api/auth/role нь хэрэглэгч, дэлгүүр, засварын газар гурвыг буцаана.
class _RolesNet extends NetworkUtil {
  @override
  Future<NetResult> getWithStatus(String url, {dynamic params}) async =>
      const NetResult(200, {
        'status': true,
        'data': [
          {'id': Roles.user, 'name': 'user', 'display_name': 'Хэрэглэгч'},
          {'id': Roles.shop, 'name': 'shop', 'display_name': 'Дэлгүүр'},
          {'id': Roles.repair, 'name': 'repair', 'display_name': 'Засвар'},
        ],
      });
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiCache.clear();
    Get.reset();
    Get.put<NetworkUtil>(_RolesNet());
  });

  test('дэлгүүр, засварын газраар бүртгүүлэх сонголт түр нуугдсан', () async {
    final c = RegisterController();
    await c.loadRoles();
    expect(RegisterController.businessSignup, isFalse);
    expect(c.roles.map((r) => r.id), [Roles.user]);
    expect(c.roleId, Roles.user);
    expect(c.isBusiness, isFalse);
  });
}
