import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/json.dart';

import 'dart:convert';

import 'package:car_health/core/models/reminder/reminder_model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Машины сануулгууд. Backend-гүй, зөвхөн төхөөрөмжийн SharedPreferences-д
/// хэрэглэгч бүрээр тусад нь (`reminders:<утас>`) хадгална: нэг утсан дээр өөр
/// хэрэглэгч нэвтэрвэл өмнөхийнхийг харахгүй.
class RemindersController extends GetxController {
  static const presets = [
    'Тос солих',
    'Даатгал',
    'Татвар',
    'Техник үзлэг',
    'Дугуй солих',
    'Бусад',
  ];
  static const _legacyKey = 'reminders';
  final String _key = 'reminders:${appController.phone}';

  var items = <Reminder>[];
  bool loading = true;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var raw = prefs.getString(_key);
      // Хуучин хувилбар бүх хэрэглэгчийнхийг нэг түлхүүрт хадгалдаг байсан:
      // анх нээсэн хэрэглэгчид шилжүүлээд хуучныг устгана.
      final legacy = prefs.getString(_legacyKey);
      if (legacy != null) {
        if (raw == null) {
          raw = legacy;
          await prefs.setString(_key, legacy);
        }
        await prefs.remove(_legacyKey);
      }
      if (raw != null) {
        items = [...jsonList(jsonDecode(raw), Reminder.fromJson)];
        _sort();
      }
    } catch (_) {
      items = [];
    }
    loading = false;
    update();
  }

  void _sort() => items.sort((a, b) => a.due.compareTo(b.due));

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final r in items) r.toJson()]),
    );
  }

  Future<void> add(String title, DateTime due, {String car = ''}) async {
    items.add(
      Reminder(
        id: DateTime.now().microsecondsSinceEpoch,
        title: title.trim(),
        due: due,
        car: car,
      ),
    );
    _sort();
    update();
    await _save();
  }

  Future<void> remove(Reminder r) async {
    final sure = await confirmDialog(
      title: 'Сануулга устгах уу?',
      message: r.title,
      confirmLabel: 'Устгах',
      danger: true,
    );
    if (!sure) return;
    items.removeWhere((e) => e.id == r.id);
    update();
    await _save();
  }
}
