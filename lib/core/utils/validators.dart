/// Формын талбаруудын нийтлэг шалгалтууд (login, register, дэлгүүрийн мэдээлэл).
library;

final _phone = RegExp(r'^\d{8}$');

/// 8 оронтой утасны дугаар эсэх.
bool isPhone(String v) => _phone.hasMatch(v.trim());

String? validatePhone(String? v) {
  if (v == null || v.trim().isEmpty) return 'Утасны дугаараа оруулна уу';
  return isPhone(v) ? null : 'Утасны дугаар 8 оронтой байх ёстой';
}

/// Заавал биш утас: хоосон бол зөвшөөрнө.
String? validateOptionalPhone(String? v) =>
    (v ?? '').trim().isEmpty ? null : validatePhone(v);

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Нууц үгээ оруулна уу';
  if (v.length < 4) return 'Нууц үг дор хаяж 4 тэмдэгттэй байх ёстой';
  return null;
}

String? validateName(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null;
