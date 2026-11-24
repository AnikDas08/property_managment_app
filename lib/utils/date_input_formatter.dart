import 'package:flutter/services.dart';

/// Formats numeric input as YYYY-MM-DD as the user types.
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    // Allow deleting naturally
    if (text.length < oldValue.text.length) {
      return newValue;
    }

    final digits = text.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final buffer = StringBuffer();
    final maxDigits = digits.length > 8 ? 8 : digits.length;

    for (int i = 0; i < maxDigits; i++) {
      if (i == 4 || i == 6) {
        buffer.write('-');
      }
      buffer.write(digits[i]);
    }

    // Preserve hyphen if user explicitly typed it right after 4 or 6 digits
    if ((digits.length == 4 || digits.length == 6) && text.endsWith('-')) {
      buffer.write('-');
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
