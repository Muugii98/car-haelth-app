import 'dart:convert';

import 'package:car_health/core/models/reminder/reminder_model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Машины сануулгууд. Backend-гүй, зөвхөн төхөөрөмжийн SharedPreferences-д хадгална.
class RemindersController extends GetxController {
  static const presets = [
    'Тос солих',
    'Даатгал',
    'Татвар',
    'Техник үзлэг',
    'Дугуй солих',
    'Бусад',
  ];
  static const _key = 'reminders';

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
      final raw = prefs.getString(_key);
      if (raw != null) {
        items = [
          for (final j in jsonDecode(raw) as List) Reminder.fromJson(j as Map),
        ];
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
    items.removeWhere((e) => e.id == r.id);
    update();
    await _save();
  }
}
