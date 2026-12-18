import 'package:flutter/services.dart';

/// Memberi titik ribuan saat mengetik: 1500000 -> 1.500.000
class RupiahInputFormatter extends TextInputFormatter {
  static const int _maxDigits = 13;

  static String format(num value) => _group(value.round().abs().toString());

  static double parse(String text) =>
      double.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static String _group(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > _maxDigits) return oldValue;
    if (digits.length > 1) digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final text = _group(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
