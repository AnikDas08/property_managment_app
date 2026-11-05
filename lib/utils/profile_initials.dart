import 'package:flutter/material.dart';

import '../constant/const_color.dart';

class ProfileInitials {
  ProfileInitials._();

  static String fromName(String? name) {
    final cleaned = (name ?? '').trim();
    if (cleaned.isEmpty) return '?';

    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      final word = parts.first;
      if (word.length == 1) return word.toUpperCase();
      return word.substring(0, 2).toUpperCase();
    }
    return ('${parts[0][0]}${parts[1][0]}').toUpperCase();
  }

  static Color colorFromName(String? name) {
    const palette = <Color>[
      ConstColor.primaryColor,
      ConstColor.tenantIconColor,
      ConstColor.contractorIconColor,
      Color(0xFF0F766E),
      Color(0xFF7C3AED),
      Color(0xFFDB2777),
      Color(0xFFEA580C),
      Color(0xFF2563EB),
    ];
    final key = (name ?? '').trim().toLowerCase();
    if (key.isEmpty) return ConstColor.primaryColor;
    return palette[key.hashCode.abs() % palette.length];
  }
}
