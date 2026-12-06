/// "5 мин өмнө", "2 цагийн өмнө", "Өчигдөр" гэх мэт.
String timeAgo(DateTime? t) {
  if (t == null) return '';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Дөнгөж сая';
  if (d.inMinutes < 60) return '${d.inMinutes} мин өмнө';
  if (d.inHours < 24) return '${d.inHours} цагийн өмнө';
  if (d.inDays == 1) return 'Өчигдөр';
  if (d.inDays < 7) return '${d.inDays} өдрийн өмнө';
  return formatDate(t);
}

String _two(int v) => v.toString().padLeft(2, '0');

/// "2026-12-06".
String formatDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// "12-06 18:30" (он харуулахгүй).
String formatShortDateTime(DateTime d) =>
    '${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';
