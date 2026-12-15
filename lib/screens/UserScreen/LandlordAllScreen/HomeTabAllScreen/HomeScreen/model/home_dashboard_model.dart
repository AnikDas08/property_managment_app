import 'package:flutter/material.dart';
import '../../../DrawerAllScreen/SmartReminders/model/smart_reminder_model.dart';

class IncomeOverviewModel {
  final double monthlyIncome;
  final String currency;
  final String formattedMonthlyIncome;
  final int occupiedPropertiesCount;
  final String occupiedPropertiesText;
  final int totalProperties;
  final int totalTenants;
  final int occupiedPercentage;

  const IncomeOverviewModel({
    required this.monthlyIncome,
    this.currency = "£",
    this.formattedMonthlyIncome = "",
    required this.occupiedPropertiesCount,
    this.occupiedPropertiesText = "",
    required this.totalProperties,
    required this.totalTenants,
    required this.occupiedPercentage,
  });

  factory IncomeOverviewModel.fromJson(Map<String, dynamic> json) {
    return IncomeOverviewModel(
      monthlyIncome: (json['monthlyIncome'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? '£',
      formattedMonthlyIncome: json['formattedMonthlyIncome']?.toString() ?? '',
      occupiedPropertiesCount: (json['occupiedPropertiesCount'] as num?)?.toInt() ?? 0,
      occupiedPropertiesText: json['occupiedPropertiesText']?.toString() ?? '',
      totalProperties: (json['totalPropertiesCount'] as num?)?.toInt() ??
          (json['totalProperties'] as num?)?.toInt() ??
          0,
      totalTenants: (json['totalTenantsCount'] as num?)?.toInt() ??
          (json['totalTenants'] as num?)?.toInt() ??
          0,
      occupiedPercentage: (json['occupancyRate'] as num?)?.toInt() ??
          (json['occupiedPercentage'] as num?)?.toInt() ??
          0,
    );
  }
}

class FinancialOverviewModel {
  final int collectedPercentage;
  final String formattedCollectedPercentage;
  final double paidAmount;
  final String formattedPaidAmount;
  final double pendingAmount;
  final String formattedPendingAmount;
  final double overdueAmount;
  final String formattedOverdueAmount;
  final double expectedTotal;
  final String formattedExpectedTotal;
  final String period;

  const FinancialOverviewModel({
    required this.collectedPercentage,
    this.formattedCollectedPercentage = "",
    required this.paidAmount,
    this.formattedPaidAmount = "",
    required this.pendingAmount,
    this.formattedPendingAmount = "",
    required this.overdueAmount,
    this.formattedOverdueAmount = "",
    this.expectedTotal = 0,
    this.formattedExpectedTotal = "",
    this.period = "",
  });

  factory FinancialOverviewModel.fromJson(Map<String, dynamic> json) {
    return FinancialOverviewModel(
      collectedPercentage: (json['collectedPercentage'] as num?)?.toInt() ?? 0,
      formattedCollectedPercentage: json['formattedCollectedPercentage']?.toString() ?? '',
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      formattedPaidAmount: json['formattedPaidAmount']?.toString() ?? '',
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0,
      formattedPendingAmount: json['formattedPendingAmount']?.toString() ?? '',
      overdueAmount: (json['overdueAmount'] as num?)?.toDouble() ?? 0,
      formattedOverdueAmount: json['formattedOverdueAmount']?.toString() ?? '',
      expectedTotal: (json['expectedTotal'] as num?)?.toDouble() ?? 0,
      formattedExpectedTotal: json['formattedExpectedTotal']?.toString() ?? '',
      period: json['period']?.toString() ?? '',
    );
  }
}

enum AttentionItemKind { overdueRent, tenantReports }

class AttentionItemModel {
  final AttentionItemKind kind;
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String? actionRoute;

  const AttentionItemModel({
    required this.kind,
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.actionRoute,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');
}

class ReminderItemModel {
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String? id;

  /// Full reminder from /utils-reminders/my-reminders, used on tap.
  final SmartReminderModel? reminder;

  const ReminderItemModel({
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.id,
    this.reminder,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');
}