import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/notification_model.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

/// Мэдэгдлийн хуудас (backend: /api/notification/*).
class NotificationsController extends GetxController {
  final NetworkUtil _http = Get.find();

  var items = <AppNotification>[];
  bool loading = true;
  bool failed = false;

  int get unread => items.where((n) => !n.read).length;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final res = await ApiCache.get(_http, '/api/notification/list');
    failed = !_apply(res);
    loading = false;
    update();
  }

  bool _apply(dynamic res) {
    if (res is! Map || res['status'] != true) return false;
    items = [
      for (final n in res['data'] as List) AppNotification.fromJson(n as Map),
    ];
    return true;
  }

  Future<void> markRead(AppNotification n) async {
    if (n.read) return;
    n.read = true; // шууд харуулаад серверт хадгална
    update();
    _apply(
      await _http.postNotShowError('/api/notification/read', {'id': n.id}),
    );
    update();
  }

  Future<void> markAllRead() async {
    for (final n in items) {
      n.read = true;
    }
    update();
    _apply(await _http.postNotShowError('/api/notification/read-all', {}));
    update();
  }
}
