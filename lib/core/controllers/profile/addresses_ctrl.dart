import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/material.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

class AddressesController extends GetxController {
  final NetworkUtil _http = Get.find();

  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final detail = TextEditingController();

  double? lat, lng;

  var items = <Address>[];
  bool loading = true;
  bool failed = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool force = false}) async {
    final res = await ApiCache.get(_http, '/api/address/list', force: force);
    failed = !_apply(res);
    loading = false;
    update();
  }

  Future<void> retry() async {
    loading = true;
    failed = false;
    update();
    await load(force: true);
  }

  /// Backend-ийн {status, data:[...]} хариугаар жагсаалтыг шинэчилнэ. Амжилттай эсэхийг буцаана.
  bool _apply(dynamic res) {
    if (res is! Map || res['status'] != true) return false;
    items = jsonList(res['data'], Address.fromJson);
    return true;
  }

  String? validateTitle(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null;

  String? validateDetail(String? v) =>
      (v == null || v.trim().isEmpty || lat == null)
      ? 'Газрын зургаас байршлаа сонгоно уу'
      : null;

  /// Газрын зураг нээж байршил сонгуулна; хаяг, lat/lng-ийг бөглөнө.
  Future<void> pickOnMap() async {
    final pick = await Get.toNamed<AddressPick>(
      '/address-map',
      arguments: {'lat': lat, 'lng': lng, 'address': detail.text},
    );
    if (pick == null) return;
    lat = pick.lat;
    lng = pick.lng;
    detail.text = pick.address;
    formKey.currentState?.validate();
  }

  void resetForm() {
    title.clear();
    detail.clear();
    lat = lng = null;
  }

  Future<void> add() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/address/save', {
        'title': title.text.trim(),
        'detail': detail.text.trim(),
        'lat': lat,
        'lng': lng,
      }),
    );
    if (!_apply(res)) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    resetForm();
    update();
    popRoute();
  }

  Future<void> setDefault(Address a) async {
    if (a.isDefault) return;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/address/default', {'id': a.id}),
    );
    if (!_apply(res)) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    update();
  }

  Future<void> remove(Address a) async {
    final sure = await confirmDialog(
      title: 'Хаяг устгах уу?',
      message: a.title,
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    final res = await runWithLoading(
      () => _http.postNotShowError('/api/address/delete', {'id': a.id}),
    );
    if (!_apply(res)) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    update();
  }

  @override
  void onClose() {
    title.dispose();
    detail.dispose();
    super.onClose();
  }
}
