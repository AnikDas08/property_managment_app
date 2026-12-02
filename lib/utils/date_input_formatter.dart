import 'package:flutter/services.dart';

/// Formats numeric input as DD/MM/YYYY as the user types.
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
      if (i == 2 || i == 4) {
        buffer.write('/');
      }
      buffer.write(digits[i]);
    }

    // Preserve slash if user explicitly typed it right after 2 or 4 digits
    if ((digits.length == 2 || digits.length == 4) && text.endsWith('/')) {
      buffer.write('/');
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
