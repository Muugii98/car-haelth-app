/// Серверийн JSON-ыг аюулгүй задлах туслахууд. Хүлээгдээгүй төрөл (null, string
/// гэх мэт) ирэхэд crash хийхгүй, хоосон/анхдагч утга буцаана.
library;

/// `num`, `"12"`, `"12.50"` (Laravel decimal) зэргийг int болгоно; үгүй бол null.
int? toIntOrNull(Object? v) {
  if (v is num) return v.toInt();
  final s = '${v ?? ''}'.trim();
  return int.tryParse(s) ?? double.tryParse(s)?.toInt();
}

/// [toIntOrNull], буруу утгад [fallback].
int toInt(Object? v, [int fallback = 0]) => toIntOrNull(v) ?? fallback;

/// `num` эсвэл `"47.91"`-ийг double болгоно; үгүй бол null.
double? toDoubleOrNull(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}'.trim());

/// [toDoubleOrNull], буруу утгад [fallback].
double toDouble(Object? v, [double fallback = 0]) =>
    toDoubleOrNull(v) ?? fallback;

/// `true`, `1`, `"1"`, `"true"` → true.
bool toBool(Object? v) => v == true || v == 1 || v == '1' || v == 'true';

/// String эсвэл null (тоо ирвэл текст болгоно).
String? strOrNull(Object? v) => v == null ? null : '$v';

/// Map бол өөрийг нь, үгүй бол null (PHP хоосон объектыг `[]` илгээдэг).
Map? mapOrNull(Object? v) => v is Map ? v : null;

/// List бол өөрийг нь, үгүй бол хоосон List.
List asList(Object? v) => v is List ? v : const [];

/// Map бол өөрийг нь, үгүй бол хоосон Map.
Map jsonMap(Object? v) => v is Map ? v : const {};

/// List-ийн Map элемент бүрийг [fromJson]-оор хувиргана; бусдыг алгасна.
List<T> jsonList<T>(Object? v, T Function(Map) fromJson) => [
  if (v is List)
    for (final e in v)
      if (e is Map) fromJson(e),
];

/// Серверийн хариуны `msg` (хоосон бол null) — алдааны dialog-д харуулна.
String? apiMsg(Object? res) {
  if (res is! Map) return null;
  final m = '${res['msg'] ?? ''}'.trim();
  return m.isEmpty ? null : m;
}
