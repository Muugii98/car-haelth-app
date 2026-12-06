import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/notification_model.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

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
    items = [...jsonList(res['data'], AppNotification.fromJson)];
    return true;
  }

  /// Серверийн хариу жагсаалт агуулсан бол түүгээр солино (зарим endpoint зөвхөн
  /// `{status, msg}` буцаана).
  void _applyIfList(dynamic res) {
    if (res is Map && res['data'] is List) _apply(res);
  }

  Future<void> markRead(AppNotification n) async {
    if (n.read) return;
    // Шууд харуулаад серверт хадгална; амжилтгүй бол зөвхөн энэ мэдэгдлийг
    // буцаана (хооронд нь хийгдсэн бусад өөрчлөлт, refresh-ийг дарахгүй).
    _setRead({n.id}, true);
    final res = await _http.postNotShowError('/api/notification/read', {
      'id': n.id,
    });
    _finish(res, {n.id});
  }

  Future<void> markAllRead() async {
    final ids = {
      for (final x in items)
        if (!x.read) x.id,
    };
    if (ids.isEmpty) return;
    _setRead(ids, true);
    final res = await _http.postNotShowError('/api/notification/read-all', {});
    _finish(res, ids);
  }

  void _setRead(Set<int> ids, bool read) {
    items = [
      for (final x in items) ids.contains(x.id) ? x.copyWith(read: read) : x,
    ];
    update();
  }

  void _finish(dynamic res, Set<int> ids) {
    if (res is Map && res['status'] == true) {
      _applyIfList(res);
      update();
      return;
    }
    _setRead(ids, false);
    Get.snackbar('Мэдэгдэл', 'Уншсан болгож чадсангүй. Дахин оролдоно уу');
  }
}
