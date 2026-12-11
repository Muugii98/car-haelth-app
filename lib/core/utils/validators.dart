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

/// Дансны дугаар: backend-тэй ижил (`^[A-Za-z0-9 ]{4,40}$`), IBAN зөвшөөрнө.
final _account = RegExp(r'^[A-Za-z0-9 ]{4,40}$');

/// Заавал бөглөх талбар: хоосон бол "[label] оруулна уу".
String? validateRequired(String? v, String label) =>
    (v ?? '').trim().isEmpty ? '$label оруулна уу' : null;

/// Дансны дугаар (заавал): 4–40 тэмдэгт, латин үсэг, тоо, зай.
String? validateBankAccount(String? v) {
  final empty = validateRequired(v, 'Дансны дугаараа');
  if (empty != null) return empty;
  return _account.hasMatch(v!.trim())
      ? null
      : 'Дансны дугаар 4–40 тэмдэгт (үсэг, тоо) байна';
}
