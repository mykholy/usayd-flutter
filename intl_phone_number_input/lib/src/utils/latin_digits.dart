import 'package:flutter/services.dart';

/// Usayd: maps Arabic-Indic (٠–٩) and Extended Arabic-Indic / Persian
/// (۰–۹) digits to ASCII 0–9. Arabic keyboards type those digits; without
/// this the digits-only and as-you-type formatters silently drop them.
String toLatinDigits(String value) {
  final out = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      out.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      out.writeCharCode(0x30 + rune - 0x06F0);
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// Text input formatter applying [toLatinDigits]; keeps the caret offset
/// (the mapping is one code unit to one code unit).
class LatinDigitsFormatter extends TextInputFormatter {
  const LatinDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = toLatinDigits(newValue.text);
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}
