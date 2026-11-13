// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/model/transaction_model.dart
import 'package:flutter/material.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';

enum TransactionStatus { paid, due, overdue, pending }

enum TransactionCategory { rent, charge }

extension TransactionStatusX on TransactionStatus {
  String get label => switch (this) {
        TransactionStatus.paid => 'Paid',
        TransactionStatus.due => 'Due',
        TransactionStatus.overdue => 'Overdue',
        TransactionStatus.pending => 'Pending',
      };

  Color get color => switch (this) {
        TransactionStatus.paid => ConstColor.tenantIconColor,
        TransactionStatus.due => ConstColor.contractorIconColor,
        TransactionStatus.overdue => ConstColor.errorColor,
        TransactionStatus.pending => ConstColor.primaryColor,
      };

  Color get bg => switch (this) {
        TransactionStatus.paid => ConstColor.tenantIconBg,
        TransactionStatus.due => ConstColor.contractorIconBg,
        TransactionStatus.overdue => ConstColor.errorBg,
        TransactionStatus.pending => ConstColor.infoBg,
      };
}

class TransactionModel {
  final String id;
  final String tenantName;
  final String? tenantAvatarUrl;
  final String propertyName;
  final String unitLabel;
  final String typeLabel;
  final double amount;
  final String dueDateLabel;
  final TransactionStatus status;
  final TransactionCategory category;
  final String? extraNoteLabel;
  final String invoiceNumber;
  final String? paidOnLabel;
  final String? paymentMethodLabel;
  final String? referenceLabel;
  final String? propertyId;
  final String? flatId;
  final String? tenantId;
  final String? periodMonth;

  const TransactionModel({
    required this.id,
    required this.tenantName,
    this.tenantAvatarUrl,
    required this.propertyName,
    required this.unitLabel,
    required this.typeLabel,
    required this.amount,
    required this.dueDateLabel,
    required this.status,
    required this.category,
    this.extraNoteLabel,
    required this.invoiceNumber,
    this.paidOnLabel,
    this.paymentMethodLabel,
    this.referenceLabel,
    this.propertyId,
    this.flatId,
    this.tenantId,
    this.periodMonth,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final tenant = json['tenant'] is Map
        ? Map<String, dynamic>.from(json['tenant'] as Map)
        : <String, dynamic>{};
    final property = json['property'] is Map
        ? Map<String, dynamic>.from(json['property'] as Map)
        : <String, dynamic>{};

    final tenantName = json['tenantName']?.toString().trim().isNotEmpty == true
        ? json['tenantName'].toString()
        : (tenant['name']?.toString() ?? '');

    final propertyTitle = json['propertyTitle']?.toString().trim() ?? '';
    final propertyName = propertyTitle.isNotEmpty
        ? propertyTitle
        : (property['propertyName']?.toString() ??
            property['streetAddress']?.toString() ??
            '');

    final unitLabel = json['unitName']?.toString().trim().isNotEmpty == true
        ? json['unitName'].toString()
        : (json['flat'] is Map
            ? (json['flat']['unitName']?.toString() ?? '')
            : '');

    final periodLabel = json['formattedPeriodMonth']?.toString().trim() ?? '';
    final dueLabel = json['formattedDueDate']?.toString().trim() ?? '';

    final avatarPath = tenant['profileImage']?.toString() ?? '';
    final avatarUrl = avatarPath.isEmpty
        ? null
        : AppApiUrl.resolveImageUrl(avatarPath);

    final flat = json['flat'] is Map
        ? Map<String, dynamic>.from(json['flat'] as Map)
        : <String, dynamic>{};

    return TransactionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      tenantName: tenantName,
      tenantAvatarUrl: avatarUrl,
      propertyName: propertyName,
      unitLabel: unitLabel,
      typeLabel: json['displayType']?.toString() ??
          json['billType']?.toString() ??
          '',
      amount: _asDouble(
        json['displayAmount'] ?? json['dueAmount'] ?? json['amount'],
      ),
      dueDateLabel: periodLabel.isNotEmpty ? periodLabel : dueLabel,
      status: _parseStatus(json),
      category: _parseCategory(json['billCategory']?.toString()),
      extraNoteLabel: json['statusLabel']?.toString(),
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      paidOnLabel: json['formattedPaidDate']?.toString(),
      paymentMethodLabel: json['paymentMethodLabel']?.toString(),
      referenceLabel: json['referenceNumber']?.toString(),
      propertyId: property['_id']?.toString() ?? property['id']?.toString(),
      flatId: flat['_id']?.toString() ?? flat['id']?.toString(),
      tenantId: tenant['_id']?.toString() ?? tenant['id']?.toString(),
      periodMonth: periodLabel.isNotEmpty
          ? periodLabel
          : json['periodMonth']?.toString(),
    );
  }

  static TransactionStatus _parseStatus(Map<String, dynamic> json) {
    if (json['isPaid'] == true) return TransactionStatus.paid;

    final status = json['status']?.toString().toLowerCase() ?? '';
    if (status == 'paid') return TransactionStatus.paid;
    if (json['isOverdue'] == true || status == 'overdue' || status == 'partial') {
      return TransactionStatus.overdue;
    }
    if (status == 'pending') return TransactionStatus.pending;
    return TransactionStatus.due;
  }

  static TransactionCategory _parseCategory(String? value) {
    final v = value?.toLowerCase() ?? '';
    if (v.contains('charge')) return TransactionCategory.charge;
    return TransactionCategory.rent;
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  TransactionModel copyWith({
    TransactionStatus? status,
    String? paidOnLabel,
    String? paymentMethodLabel,
    String? referenceLabel,
  }) {
    return TransactionModel(
      id: id,
      tenantName: tenantName,
      tenantAvatarUrl: tenantAvatarUrl,
      propertyName: propertyName,
      unitLabel: unitLabel,
      typeLabel: typeLabel,
      amount: amount,
      dueDateLabel: dueDateLabel,
      status: status ?? this.status,
      category: category,
      extraNoteLabel: extraNoteLabel,
      invoiceNumber: invoiceNumber,
      paidOnLabel: paidOnLabel ?? this.paidOnLabel,
      paymentMethodLabel: paymentMethodLabel ?? this.paymentMethodLabel,
      referenceLabel: referenceLabel ?? this.referenceLabel,
      propertyId: propertyId,
      flatId: flatId,
      tenantId: tenantId,
      periodMonth: periodMonth,
    );
  }
}
