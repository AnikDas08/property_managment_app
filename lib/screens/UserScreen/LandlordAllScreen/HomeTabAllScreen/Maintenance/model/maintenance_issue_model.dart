// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart
import 'package:flutter/material.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import 'contractor_model.dart';
import 'maintenance_property_model.dart';

enum IssueStatus { open, assigned, inProgress, done }
enum IssuePriority { low, medium, high, urgent }
enum IssueLocationType { unit, communal }

extension IssueStatusX on IssueStatus {
  String get label => switch (this) {
    IssueStatus.open => 'Open',
    IssueStatus.assigned => 'Assigned',
    IssueStatus.inProgress => 'In progress',
    IssueStatus.done => 'Done',
  };

  Color get color => switch (this) {
    IssueStatus.open => ConstColor.tenantIconColor,
    IssueStatus.assigned || IssueStatus.inProgress => ConstColor.primaryColor,
    IssueStatus.done => ConstColor.tenantIconColor,
  };

  Color get bg => switch (this) {
    IssueStatus.open => ConstColor.tenantIconBg,
    IssueStatus.assigned || IssueStatus.inProgress => ConstColor.infoBg,
    IssueStatus.done => ConstColor.tenantIconBg,
  };

  String get detailTagLabel => switch (this) {
    IssueStatus.open => 'Needs contractor',
    IssueStatus.assigned => 'Assigned',
    IssueStatus.inProgress => 'In progress',
    IssueStatus.done => 'Completed',
  };

  Color get detailTagColor => this == IssueStatus.open ? ConstColor.purpleColor : color;
  Color get detailTagBg => this == IssueStatus.open ? ConstColor.purpleBg : bg;

  int get stepIndex => switch (this) {
    IssueStatus.open => 0,
    IssueStatus.assigned => 1,
    IssueStatus.inProgress => 2,
    IssueStatus.done => 3,
  };
}

extension IssuePriorityX on IssuePriority {
  String get label => switch (this) {
    IssuePriority.low => 'Low',
    IssuePriority.medium => 'Medium',
    IssuePriority.high => 'High',
    IssuePriority.urgent => 'Urgent',
  };

  Color get color => switch (this) {
    IssuePriority.low => ConstColor.tenantIconColor,
    IssuePriority.medium => ConstColor.contractorIconColor,
    IssuePriority.high || IssuePriority.urgent => ConstColor.errorColor,
  };

  Color get bg => switch (this) {
    IssuePriority.low => ConstColor.tenantIconBg,
    IssuePriority.medium => ConstColor.contractorIconBg,
    IssuePriority.high || IssuePriority.urgent => ConstColor.errorBg,
  };
}

class MaintenanceIssueModel {
  final String id;
  final String refCode;
  final String title;
  final String description;
  final String propertyName;
  final String unitLabel;
  final String tenantName;
  final String tenantPhone;
  final String? tenantImage;
  final IssueTypeModel issueType;
  final IssuePriority priority;
  final IssueStatus status;
  final List<String> photoUrls;
  final List<String> videoUrls;
  final int videoCount;
  final String reportedAgoLabel;
  final bool tenantPays;
  final bool isTenantReported;
  final ContractorModel? assignedContractor;
  final String? visitLabel;

  static const String defaultListImage =
      'assets/images/home_screen_property.png';

  const MaintenanceIssueModel({
    required this.id,
    required this.refCode,
    required this.title,
    required this.description,
    required this.propertyName,
    required this.unitLabel,
    required this.tenantName,
    required this.tenantPhone,
    this.tenantImage,
    required this.issueType,
    required this.priority,
    required this.status,
    required this.photoUrls,
    this.videoUrls = const [],
    required this.videoCount,
    required this.reportedAgoLabel,
    required this.tenantPays,
    required this.isTenantReported,
    this.assignedContractor,
    this.visitLabel,
  });

  /// First usable photo, otherwise the shared default asset (never null/empty).
  String get listThumbnailUrl {
    for (final url in photoUrls) {
      final trimmed = url.trim();
      if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') continue;
      return trimmed;
    }
    return defaultListImage;
  }

  factory MaintenanceIssueModel.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final refCode = json['jobId']?.toString() ?? '#REQ';
    final title = json['issueTitle']?.toString() ?? 'Maintenance Issue';
    final description = json['description']?.toString() ?? '';

    String propertyName = '';
    if (json['property'] is Map) {
      propertyName =
          json['property']['propertyName']?.toString() ??
          json['property']['name']?.toString() ??
          '';
    }
    if (propertyName.isEmpty) {
      propertyName = json['locationInProperty']?.toString() ?? '';
    }

    String unitLabel = '';
    if (json['flat'] is Map) {
      unitLabel = json['flat']['unitName']?.toString() ?? '';
    }
    if (unitLabel.isEmpty &&
        json['locationType']?.toString().toLowerCase() == 'communal') {
      unitLabel = 'Communal';
    }

    String tenantName = '';
    String tenantPhone = '';
    String? tenantImage;
    if (json['requestedBy'] is Map) {
      final requestedBy = Map<String, dynamic>.from(json['requestedBy'] as Map);
      tenantName = requestedBy['name']?.toString() ?? '';
      tenantPhone = requestedBy['phone']?.toString() ?? '';
      final pImg = requestedBy['profileImage']?.toString();
      if (pImg != null && pImg.isNotEmpty) {
        tenantImage = AppApiUrl.resolveImageUrl(pImg);
      }
    }
    if (json['tenant'] is Map) {
      final tenant = Map<String, dynamic>.from(json['tenant'] as Map);
      if (tenantName.isEmpty) {
        tenantName = tenant['name']?.toString() ?? '';
      }
      if (tenantPhone.isEmpty) {
        tenantPhone = tenant['phone']?.toString() ?? '';
      }
      if (tenantImage == null || tenantImage.isEmpty) {
        final pImg = tenant['profileImage']?.toString();
        if (pImg != null && pImg.isNotEmpty) {
          tenantImage = AppApiUrl.resolveImageUrl(pImg);
        }
      }
    }

    String typeId = '';
    String typeName = 'General';
    if (json['issueType'] is Map) {
      final type = Map<String, dynamic>.from(json['issueType'] as Map);
      typeId = type['_id']?.toString() ?? type['id']?.toString() ?? '';
      typeName = type['name']?.toString() ?? 'General';
    }

    final priorityStr = json['priority']?.toString().toLowerCase() ?? 'medium';
    final priority = switch (priorityStr) {
      'urgent' => IssuePriority.urgent,
      'high' => IssuePriority.high,
      'low' => IssuePriority.low,
      _ => IssuePriority.medium,
    };

    final statusStr = json['status']?.toString().toLowerCase() ?? 'pending';
    final status = switch (statusStr) {
      'assigned' || 'scheduled' => IssueStatus.assigned,
      'in_progress' ||
      'inprogress' ||
      'waiting_approval' ||
      'invoice_submitted' ||
      'invoice_rejected' =>
        IssueStatus.inProgress,
      'done' || 'completed' => IssueStatus.done,
      _ => IssueStatus.open,
    };

    final photoUrls = <String>[];
    final videoUrls = <String>[];
    final attachments = json['attachments'] as List<dynamic>?;
    if (attachments != null) {
      for (final att in attachments) {
        final raw = att.toString();
        final resolved = AppApiUrl.resolveImageUrl(raw);
        if (resolved.isEmpty) continue;
        if (_isVideoPath(raw) || _isVideoPath(resolved)) {
          if (!videoUrls.contains(resolved)) videoUrls.add(resolved);
        } else if (!photoUrls.contains(resolved)) {
          photoUrls.add(resolved);
        }
      }
    }

    ContractorModel? assignedContractor;
    if (json['contractor'] is Map) {
      assignedContractor = ContractorModel.fromJson(
        Map<String, dynamic>.from(json['contractor'] as Map),
      );
    }

    String? visitLabel;
    final scheduledTime = json['scheduledTime']?.toString() ?? '';
    final scheduledDate = json['scheduledDate']?.toString() ?? '';
    if (scheduledTime.isNotEmpty || scheduledDate.isNotEmpty) {
      final dt = DateTime.tryParse(scheduledDate)?.toLocal();
      final datePart = dt == null
          ? ''
          : '${dt.day}/${dt.month}/${dt.year}';
      visitLabel = [
        if (datePart.isNotEmpty) datePart,
        if (scheduledTime.isNotEmpty) scheduledTime,
      ].join(' · ');
    }

    final requesterRole =
        json['requesterRole']?.toString().toLowerCase() ?? '';
    final isTenantReported = requesterRole == 'tenant' ||
        (json['requestedBy'] is Map &&
            json['requestedBy']['role']?.toString().toLowerCase() ==
                'tenant');

    return MaintenanceIssueModel(
      id: id,
      refCode: refCode,
      title: title,
      description: description,
      propertyName: propertyName,
      unitLabel: unitLabel,
      tenantName: tenantName,
      tenantPhone: tenantPhone,
      tenantImage: tenantImage,
      issueType: IssueTypeModel(
        id: typeId.isNotEmpty ? typeId : typeName.toLowerCase(),
        label: typeName,
        color: _colorForIssueType(typeName),
        bg: _bgForIssueType(typeName),
      ),
      priority: priority,
      status: status,
      photoUrls: photoUrls,
      videoUrls: videoUrls,
      videoCount: videoUrls.length,
      reportedAgoLabel: json['timeAgo']?.toString() ?? 'Recently',
      tenantPays: json['paidBy']?.toString().toLowerCase() == 'tenant',
      isTenantReported: isTenantReported,
      assignedContractor: assignedContractor,
      visitLabel: visitLabel?.isNotEmpty == true ? visitLabel : null,
    );
  }

  static Color _colorForIssueType(String name) {
    final n = name.toLowerCase();
    if (n.contains('plumb')) return ConstColor.primaryColor;
    if (n.contains('heat') || n.contains('boiler') || n.contains('gas')) {
      return ConstColor.contractorIconColor;
    }
    if (n.contains('electric')) return ConstColor.purpleColor;
    return ConstColor.tenantIconColor;
  }

  static Color _bgForIssueType(String name) {
    final n = name.toLowerCase();
    if (n.contains('plumb')) return ConstColor.infoBg;
    if (n.contains('heat') || n.contains('boiler') || n.contains('gas')) {
      return ConstColor.contractorIconBg;
    }
    if (n.contains('electric')) return ConstColor.purpleBg;
    return ConstColor.tenantIconBg;
  }

  MaintenanceIssueModel copyWith({
    IssueStatus? status,
    ContractorModel? assignedContractor,
    String? visitLabel,
    String? tenantImage,
  }) {
    return MaintenanceIssueModel(
      id: id,
      refCode: refCode,
      title: title,
      description: description,
      propertyName: propertyName,
      unitLabel: unitLabel,
      tenantName: tenantName,
      tenantPhone: tenantPhone,
      tenantImage: tenantImage ?? this.tenantImage,
      issueType: issueType,
      priority: priority,
      status: status ?? this.status,
      photoUrls: photoUrls,
      videoUrls: videoUrls,
      videoCount: videoCount,
      reportedAgoLabel: reportedAgoLabel,
      tenantPays: tenantPays,
      isTenantReported: isTenantReported,
      assignedContractor: assignedContractor ?? this.assignedContractor,
      visitLabel: visitLabel ?? this.visitLabel,
    );
  }

  static bool _isVideoPath(String path) {
    final lower = path.toLowerCase().split('?').first;
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.avi') ||
        lower.endsWith('.mkv');
  }
}