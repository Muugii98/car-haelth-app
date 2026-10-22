import 'package:flutter/services.dart';

String groupDigits(int v) =>
    v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

String money(int v, {String zero = '₮—'}) =>
    v == 0 ? zero : '₮${groupDigits(v)}';

/// Үнэ оруулах талбарт мянгатын таслал автоматаар тавина: 85000 → 85,000.
class MoneyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = groupDigits(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// "85,000" → 85000. Буруу бол 0.
int parseMoney(String s) => int.tryParse(s.replaceAll(RegExp(r'\D'), '')) ?? 0;
