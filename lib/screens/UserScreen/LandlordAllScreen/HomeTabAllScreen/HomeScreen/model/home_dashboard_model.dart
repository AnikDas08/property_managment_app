import 'package:flutter/material.dart';

class IncomeOverviewModel {
  final double monthlyIncome;
  final int occupiedPropertiesCount;
  final int totalProperties;
  final int totalTenants;
  final int occupiedPercentage;

  const IncomeOverviewModel({
    required this.monthlyIncome,
    required this.occupiedPropertiesCount,
    required this.totalProperties,
    required this.totalTenants,
    required this.occupiedPercentage,
  });
}

class FinancialOverviewModel {
  final int collectedPercentage;
  final double paidAmount;
  final double pendingAmount;
  final double overdueAmount;

  const FinancialOverviewModel({
    required this.collectedPercentage,
    required this.paidAmount,
    required this.pendingAmount,
    required this.overdueAmount,
  });
}

class AttentionItemModel {
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const AttentionItemModel({
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');
}

class ReminderItemModel {
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const ReminderItemModel({
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');
}