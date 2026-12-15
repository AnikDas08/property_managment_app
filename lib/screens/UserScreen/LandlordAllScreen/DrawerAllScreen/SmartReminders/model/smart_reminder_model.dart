import 'package:flutter/material.dart';
import '../../../../../../constant/const_color.dart';
import '../../../PropertiesAllScreen/PropertyDetail/Records/model/records_model.dart';

// lib/screens/UserScreen/LandlordAllScreen/SmartReminders/model/smart_reminder_model.dart
enum ReminderCategory { overdue, dueSoon, upcoming }

class SmartReminderVisual {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const SmartReminderVisual({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}

class SmartReminderModel {
  final String id;
  final String title;
  final String propertyName;
  final String? propertyId;
  final String? flatLabel;
  final DateTime expiryDate;
  final String expiryDateLabel;
  final String daysLateLabel;
  final ReminderCategory category;
  final String? note;
  final String? status;
  final String? statusText;
  final String? sourceType;

  /// 'smart' = general reminder, 'utils' = created from a compliance type.
  final String? source;

  /// Set when this reminder belongs to a compliance type (gas_safety,
  /// electrical, ...); tapping it opens that compliance screen.
  final ComplianceType? complianceType;

  const SmartReminderModel({
    required this.id,
    required this.title,
    required this.propertyName,
    this.propertyId,
    this.flatLabel,
    required this.expiryDate,
    required this.expiryDateLabel,
    required this.daysLateLabel,
    required this.category,
    this.note,
    this.status,
    this.statusText,
    this.sourceType,
    this.source,
    this.complianceType,
  });

  bool get isComplianceReminder => complianceType != null;

  String get _typeKey => (sourceType ?? '').toLowerCase().trim();

  /// Reminder from Records → Appliances.
  bool get isApplianceReminder => !isComplianceReminder && _typeKey.contains('appliance');

  /// Reminder from Records → Safety & Alarms.
  bool get isSafetyAlarmReminder =>
      !isComplianceReminder &&
      !isApplianceReminder &&
      (_typeKey.contains('alarm') || _typeKey.contains('safety'));

  /// Has a fixed type icon/colour (compliance, appliance, safety alarm).
  bool get hasTypeVisual =>
      isComplianceReminder || isApplianceReminder || isSafetyAlarmReminder;

  static ComplianceType? complianceTypeFromKey(String? key) {
    final k = (key ?? '').trim().toLowerCase();
    if (k.isEmpty) return null;
    for (final t in ComplianceType.values) {
      if (t == ComplianceType.otherDocuments) continue;
      if (t.apiKey == k || t.deleteApiKey.toLowerCase() == k) return t;
    }
    return null;
  }

  static String _fallbackTitle(ComplianceType? ct, String? type) {
    if (ct != null) return _complianceTitle(ct);
    final k = (type ?? '').toLowerCase();
    if (k.contains('appliance')) return 'Appliance Warranty';
    if (k.contains('alarm') || k.contains('safety')) return 'Safety Alarm Check';
    return 'Reminder';
  }

  static String _complianceTitle(ComplianceType t) => switch (t) {
        ComplianceType.gasSafety => 'Gas Safety Renewal',
        ComplianceType.electricalEicr => 'Electrical (EICR) Renewal',
        ComplianceType.energyPerformance => 'Energy Performance Renewal',
        ComplianceType.landlordInsurance => 'Landlord Insurance Renewal',
        ComplianceType.depositProtection => 'Deposit Protection Renewal',
        ComplianceType.propertyLicence => 'Property Licence Renewal',
        ComplianceType.otherDocuments => 'Document Reminder',
      };

  SmartReminderVisual get visual {
    // Compliance reminder: same icon and colour as its Compliance screen.
    final ct = complianceType;
    if (ct != null) {
      return SmartReminderVisual(
        icon: ct.icon,
        iconColor: ct.iconColor,
        bgColor: ct.iconColor.withAlpha(30),
      );
    }
    // Same icon and colour as the Records → Appliances / Safety & Alarms tiles.
    if (isApplianceReminder) {
      return const SmartReminderVisual(
        icon: Icons.local_fire_department_outlined,
        iconColor: ConstColor.errorColor,
        bgColor: ConstColor.errorBg,
      );
    }
    if (isSafetyAlarmReminder) {
      return const SmartReminderVisual(
        icon: Icons.notifications_active_outlined,
        iconColor: ConstColor.contractorIconColor,
        bgColor: ConstColor.contractorIconBg,
      );
    }

    final key = (sourceType ?? '').toLowerCase().trim();
    final t = title.toLowerCase();

    if (key.contains('gas') || t.contains('gas') || t.contains('cp12')) {
      return const SmartReminderVisual(
        icon: Icons.water_drop_outlined,
        iconColor: Color(0xFF0288D1),
        bgColor: Color(0xFFE1F5FE),
      );
    }
    if (key.contains('electrical') ||
        key.contains('eicr') ||
        t.contains('electrical') ||
        t.contains('eicr')) {
      return const SmartReminderVisual(
        icon: Icons.bolt_outlined,
        iconColor: Color(0xFFF57C00),
        bgColor: Color(0xFFFFF3E0),
      );
    }
    if (key.contains('energy') ||
        key.contains('epc') ||
        t.contains('energy') ||
        t.contains('epc')) {
      return const SmartReminderVisual(
        icon: Icons.eco_outlined,
        iconColor: Color(0xFF2E7D32),
        bgColor: Color(0xFFE8F5E9),
      );
    }
    if (key.contains('insurance') || t.contains('insurance')) {
      return const SmartReminderVisual(
        icon: Icons.shield_outlined,
        iconColor: Color(0xFF6A1B9A),
        bgColor: Color(0xFFF3E5F5),
      );
    }
    if (key.contains('deposit') || t.contains('deposit')) {
      return const SmartReminderVisual(
        icon: Icons.shield_outlined,
        iconColor: Color(0xFF1565C0),
        bgColor: Color(0xFFE3F2FD),
      );
    }
    if (key.contains('licence') ||
        key.contains('license') ||
        t.contains('licence') ||
        t.contains('license')) {
      return const SmartReminderVisual(
        icon: Icons.verified_user_outlined,
        iconColor: Color(0xFF37474F),
        bgColor: Color(0xFFECEFF1),
      );
    }
    if (key.contains('safety') ||
        key.contains('alarm') ||
        t.contains('alarm') ||
        t.contains('smoke')) {
      return const SmartReminderVisual(
        icon: Icons.notifications_active_outlined,
        iconColor: ConstColor.contractorIconColor,
        bgColor: ConstColor.contractorIconBg,
      );
    }
    if (key.contains('appliance') || t.contains('appliance') || t.contains('boiler')) {
      return const SmartReminderVisual(
        icon: Icons.local_fire_department_outlined,
        iconColor: ConstColor.errorColor,
        bgColor: ConstColor.errorBg,
      );
    }
    if (key.contains('inventory') || t.contains('inventory')) {
      return const SmartReminderVisual(
        icon: Icons.inventory_2_outlined,
        iconColor: ConstColor.purpleColor,
        bgColor: ConstColor.purpleBg,
      );
    }
    if (key.contains('bin_blue') || t.contains('blue bin')) {
      return const SmartReminderVisual(
        icon: Icons.delete_rounded,
        iconColor: Color(0xFF2563EB),
        bgColor: Color(0xFFEFF6FF),
      );
    }
    if (key.contains('bin_brown') || t.contains('brown bin')) {
      return const SmartReminderVisual(
        icon: Icons.delete_rounded,
        iconColor: Color(0xFF8B4513),
        bgColor: Color(0xFFFDF4EB),
      );
    }
    if (key.contains('bin_grey') || t.contains('grey bin')) {
      return const SmartReminderVisual(
        icon: Icons.delete_rounded,
        iconColor: Color(0xFF64748B),
        bgColor: Color(0xFFF1F5F9),
      );
    }
    if (key.contains('bin_green') || t.contains('green bin')) {
      return const SmartReminderVisual(
        icon: Icons.delete_rounded,
        iconColor: Color(0xFF16A34A),
        bgColor: Color(0xFFECFDF5),
      );
    }

    return const SmartReminderVisual(
      icon: Icons.notifications_none_rounded,
      iconColor: ConstColor.primaryColor,
      bgColor: ConstColor.infoBg,
    );
  }

  factory SmartReminderModel.fromJson(Map<String, dynamic> json) {
    String propertyName = '';
    String? propertyId;
    if (json['property'] is Map) {
      final p = json['property'] as Map;
      propertyName = p['propertyName']?.toString() ??
          p['name']?.toString() ??
          '';
      propertyId = p['_id']?.toString() ?? p['id']?.toString();
    } else if (json['property'] != null) {
      propertyId = json['property'].toString();
      propertyName = json['propertyName']?.toString() ?? '';
    }
    propertyId ??= json['propertyId']?.toString();

    // General reminders use `dueDate`; compliance (utils) reminders use
    // `reminderDate`; /utils-reminders/all adds a common `date`.
    final dueRaw = json['dueDate']?.toString() ??
        json['reminderDate']?.toString() ??
        json['date']?.toString() ??
        json['expiryDate']?.toString() ??
        '';
    final dueDate = DateTime.tryParse(dueRaw)?.toLocal() ?? DateTime.now();

    final source = json['source']?.toString();
    final complianceType = complianceTypeFromKey(json['type']?.toString());

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final dayDiff = dueDay.difference(today).inDays;

    final status = json['status']?.toString().toLowerCase().trim() ?? '';
    final normalizedStatus = status.replaceAll(' ', '_').replaceAll('-', '_');
    // Compliance reminders carry no status, so work it out from the date.
    final isOverdue = json['isOverdue'] == true ||
        normalizedStatus == 'overdue' ||
        normalizedStatus == 'late' ||
        (status.isEmpty && json['isOverdue'] == null && dayDiff < 0);
    // UI only has Overdue / Due Soon — treat every non-overdue item as due soon
    final category =
        isOverdue ? ReminderCategory.overdue : ReminderCategory.dueSoon;

    final statusText = json['statusText']?.toString();
    final daysLate =
        (json['daysLate'] as num?)?.toInt() ?? (dayDiff < 0 ? -dayDiff : null);
    final daysRemaining = (json['daysRemaining'] as num?)?.toInt() ??
        (dayDiff >= 0 ? dayDiff : null);

    String daysLateLabel;
    if (statusText != null && statusText.isNotEmpty) {
      daysLateLabel = statusText;
    } else if (isOverdue && daysLate != null) {
      daysLateLabel = '$daysLate day${daysLate == 1 ? '' : 's'} late';
    } else if (!isOverdue && daysRemaining == 0) {
      daysLateLabel = 'Due today';
    } else if (daysRemaining != null && daysRemaining > 0) {
      daysLateLabel = '$daysRemaining day${daysRemaining == 1 ? '' : 's'} left';
    } else {
      daysLateLabel = isOverdue ? 'Overdue' : 'Upcoming';
    }

    return SmartReminderModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: (json['title']?.toString().trim().isNotEmpty ?? false)
          ? json['title'].toString()
          : _fallbackTitle(complianceType, json['type']?.toString()),
      propertyName: propertyName,
      propertyId: propertyId,
      flatLabel: json['flatLabel']?.toString() ?? json['flat']?.toString(),
      expiryDate: dueDate,
      expiryDateLabel: _formatDate(dueDate),
      daysLateLabel: daysLateLabel,
      category: category,
      note: json['note']?.toString(),
      status: json['status']?.toString(),
      statusText: statusText,
      sourceType: json['sourceType']?.toString() ??
          json['type']?.toString() ??
          json['category']?.toString(),
      source: source,
      complianceType: complianceType,
    );
  }

  static String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
