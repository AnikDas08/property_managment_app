import 'package:flutter/material.dart';

enum BinColorType { blue, brown, grey, green, extra }

extension BinColorTypeX on BinColorType {
  String get label => switch (this) {
    BinColorType.blue => 'Blue Bin',
    BinColorType.brown => 'Brown Bin',
    BinColorType.grey => 'Grey Bin',
    BinColorType.green => 'Green Bin',
    BinColorType.extra => 'Extra Bin',
  };

  Color get color => switch (this) {
    BinColorType.blue => const Color(0xFF2563EB),
    BinColorType.brown => const Color(0xFF8B4513),
    BinColorType.grey => const Color(0xFF64748B),
    BinColorType.green => const Color(0xFF16A34A),
    BinColorType.extra => const Color(0xFF7C3AED),
  };

  Color get bgColor => switch (this) {
    BinColorType.blue => const Color(0xFFEFF6FF),
    BinColorType.brown => const Color(0xFFFDF4EB),
    BinColorType.grey => const Color(0xFFF1F5F9),
    BinColorType.green => const Color(0xFFECFDF5),
    BinColorType.extra => const Color(0xFFF5F3FF),
  };

  Color get borderColor => color.withAlpha(70);
}

class BinScheduleModel {
  BinScheduleModel({
    required this.type,
    this.frequency = '',
    this.day = '',
    this.reminderEnabled = true,
  });

  final BinColorType type;
  String frequency;
  String day;
  bool reminderEnabled;

  static const List<String> frequencyOptions = [
    'Weekly',
    'Fortnightly',
    'Monthly',
    'Not set',
  ];

  static const List<String> dayOptions = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  bool get isConfigured =>
      frequency.isNotEmpty && frequency != 'Not set' && day.isNotEmpty;

  /// Returns the day 1 day before [day] for Smart Reminder display.
  String get reminderDayLabel {
    final idx = dayOptions.indexWhere(
      (d) => d.toLowerCase() == day.trim().toLowerCase(),
    );
    if (idx == -1) return '';
    final prevIdx = (idx - 1 + dayOptions.length) % dayOptions.length;
    return dayOptions[prevIdx];
  }

  BinScheduleModel copy() => BinScheduleModel(
    type: type,
    frequency: frequency,
    day: day,
    reminderEnabled: reminderEnabled,
  );

  static List<BinScheduleModel> defaults() => BinColorType.values
      .map((t) => BinScheduleModel(type: t))
      .toList();

  /// Encodes all configured bins into a single string compatible with
  /// the existing `council.bins` string field on the backend.
  static String encodeToString(List<BinScheduleModel> bins) {
    final parts = <String>[];
    for (final b in bins) {
      if (!b.isConfigured) continue;
      final remTag = b.reminderEnabled ? ' [Reminder]' : '';
      parts.add('${b.type.label}: ${b.frequency} · ${b.day}$remTag');
    }
    return parts.join(' | ');
  }

  /// Parses either a backend string or list into the 5 bin items.
  static List<BinScheduleModel> parse(dynamic raw) {
    final result = defaults();
    if (raw == null) return result;

    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final colorStr = item['color']?.toString().toLowerCase().trim() ?? '';
          final match = result.firstWhere(
            (b) => b.type.name == colorStr,
            orElse: () => result.first,
          );
          if (match.type.name == colorStr) {
            match.frequency = item['frequency']?.toString() ?? '';
            match.day = item['day']?.toString() ?? '';
            match.reminderEnabled = item['reminderEnabled'] != false;
          }
        }
      }
      return result;
    }

    final text = raw.toString().trim();
    if (text.isEmpty) return result;

    for (final segment in text.split('|')) {
      final seg = segment.trim();
      for (final bin in result) {
        if (seg.toLowerCase().startsWith(bin.type.label.toLowerCase())) {
          final hasReminder = seg.contains('[Reminder]');
          final cleaned = seg
              .replaceFirst(RegExp(bin.type.label, caseSensitive: false), '')
              .replaceFirst(':', '')
              .replaceAll('[Reminder]', '')
              .trim();
          final pieces = cleaned.split('·').map((e) => e.trim()).toList();
          if (pieces.isNotEmpty && frequencyOptions.contains(pieces[0])) {
            bin.frequency = pieces[0];
          }
          if (pieces.length > 1 && dayOptions.contains(pieces[1])) {
            bin.day = pieces[1];
          }
          bin.reminderEnabled = hasReminder;
        }
      }
    }

    return result;
  }
}

