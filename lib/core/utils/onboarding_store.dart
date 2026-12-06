import 'package:shared_preferences/shared_preferences.dart';

/// Анх нээхэд нэг удаа харуулах танилцуулгыг үзсэн эсэх (SharedPreferences).
class Onboarding {
  static const _key = 'onboarded';

  static Future<bool> seen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      return true; // уншиж чадахгүй бол хэрэглэгчийг гацаахгүй
    }
  }

  static Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {}
  }
}
