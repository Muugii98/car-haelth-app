import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/network_util.dart';
import 'package:get/get.dart';

/// Хууль эрх зүйн хуудас (үйлчилгээний нөхцөл / нууцлалын бодлого):
/// `contents` хүснэгтээс API-аар авна (/api/content/legal?type=...).
class LegalController extends GetxController {
  final NetworkUtil _http = Get.find();

  LegalController(this.type);

  /// contents.type: 2 = үйлчилгээний нөхцөл, 3 = нууцлалын бодлого.
  final int type;

  String title = '';
  String body = '';
  bool loading = true;
  bool failed = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading = true;
    failed = false;
    update();
    final res = await ApiCache.get(
      _http,
      '/api/content/legal',
      params: {'type': type},
    );
    if (res is Map && res['status'] == true) {
      final d = jsonMap(res['data']);
      title = '${d['title'] ?? ''}';
      body = '${d['body'] ?? ''}';
      failed = body.trim().isEmpty;
    } else {
      failed = true;
    }
    loading = false;
    update();
  }
}
