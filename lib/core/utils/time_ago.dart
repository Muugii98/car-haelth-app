/// "5 мин өмнө", "2 цагийн өмнө", "Өчигдөр" гэх мэт.
String timeAgo(DateTime? t) {
  if (t == null) return '';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Дөнгөж сая';
  if (d.inMinutes < 60) return '${d.inMinutes} мин өмнө';
  if (d.inHours < 24) return '${d.inHours} цагийн өмнө';
  if (d.inDays == 1) return 'Өчигдөр';
  if (d.inDays < 7) return '${d.inDays} өдрийн өмнө';
  return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}
