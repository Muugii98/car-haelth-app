import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/ui/views/component/result_dialog.dart';
import 'package:car_health/ui/views/profile/address_map_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';

class AddressesController extends GetxController {
  final NetworkUtil _http = Get.find();

  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final detail = TextEditingController();

  double? lat, lng;

  var items = <Address>[];
  bool loading = true;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final res = await ApiCache.get(_http, '/api/address/list');
    _apply(res);
    loading = false;
    update();
  }

  /// Backend-ийн {status, data:[...]} хариугаар жагсаалтыг шинэчилнэ. Амжилттай эсэхийг буцаана.
  bool _apply(dynamic res) {
    if (res is! Map || res['status'] != true) return false;
    items = [for (final a in res['data'] as List) Address.fromJson(a as Map)];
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
    final pick = await Get.to<AddressPick>(
      () => AddressMapPage(lat: lat, lng: lng, initialAddress: detail.text),
      fullscreenDialog: true,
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
    showLoading();
    final res = await _http.postNotShowError('/api/address/save', {
      'title': title.text.trim(),
      'detail': detail.text.trim(),
      'lat': lat,
      'lng': lng,
    });
    hideLoading();
    if (!_apply(res)) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    resetForm();
    update();
    Get.back();
  }

  Future<void> setDefault(Address a) async {
    if (a.isDefault) return;
    showLoading();
    final res = await _http.postNotShowError('/api/address/default', {
      'id': a.id,
    });
    hideLoading();
    if (!_apply(res)) {
      await showResultDialog(success: false, title: 'Алдаа гарлаа');
      return;
    }
    update();
  }

  Future<void> remove(Address a) async {
    showLoading();
    final res = await _http.postNotShowError('/api/address/delete', {
      'id': a.id,
    });
    hideLoading();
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
