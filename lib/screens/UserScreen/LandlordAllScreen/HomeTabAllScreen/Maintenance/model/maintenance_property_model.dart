// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart
import 'package:flutter/material.dart';

class IssueTypeModel {
  final String id;
  final String label;
  final Color color;
  final Color bg;
  const IssueTypeModel({
    required this.id,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueTypeModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class CommunalAreaOption {
  final String id;
  final String name;

  const CommunalAreaOption({required this.id, required this.name});

  factory CommunalAreaOption.fromJson(Map<String, dynamic> json) {
    return CommunalAreaOption(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunalAreaOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
