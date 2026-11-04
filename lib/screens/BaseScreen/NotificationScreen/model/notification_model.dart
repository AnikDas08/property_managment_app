// lib/screens/UserScreen/NotificationScreen/model/notification_model.dart
import 'package:flutter/material.dart';
import '../../../../constant/const_color.dart';
import '../../../../constant/const_icons.dart';

class NotificationItemModel {
  final String id;
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String time;
  final bool isUnread;
  final String? type;
  final String? referenceModel;
  final String? referenceId;
  final DateTime? createdAt;

  const NotificationItemModel({
    this.id = '',
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isUnread = false,
    this.type,
    this.referenceModel,
    this.referenceId,
    this.createdAt,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal();
    final type = json['type']?.toString() ?? '';
    final style = _styleForType(type, json['referenceModel']?.toString());

    String? referenceId;
    final ref = json['referenceId'];
    if (ref is Map) {
      referenceId = ref['_id']?.toString() ?? ref['id']?.toString();
    } else if (ref != null) {
      referenceId = ref.toString();
    }

    return NotificationItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      icon: style.icon,
      svgPath: style.svgPath,
      iconColor: style.iconColor,
      iconBg: style.iconBg,
      title: json['title']?.toString() ?? '',
      subtitle: json['text']?.toString() ??
          json['subtitle']?.toString() ??
          json['body']?.toString() ??
          '',
      time: _formatTime(createdAt),
      isUnread: json['read'] != true,
      type: type,
      referenceModel: json['referenceModel']?.toString(),
      referenceId: referenceId,
      createdAt: createdAt,
    );
  }

  NotificationItemModel copyWith({bool? isUnread}) {
    return NotificationItemModel(
      id: id,
      icon: icon,
      svgPath: svgPath,
      iconColor: iconColor,
      iconBg: iconBg,
      title: title,
      subtitle: subtitle,
      time: time,
      isUnread: isUnread ?? this.isUnread,
      type: type,
      referenceModel: referenceModel,
      referenceId: referenceId,
      createdAt: createdAt,
    );
  }

  static _NotificationStyle _styleForType(String type, String? referenceModel) {
    final t = type.toLowerCase();
    final ref = (referenceModel ?? '').toLowerCase();

    if (t.contains('compliance') ||
        t.contains('reminder') ||
        ref.contains('smartreminder')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.gasCertificateExpiryIcon,
        iconColor: ConstColor.contractorIconColor,
        iconBg: ConstColor.contractorIconBg,
      );
    }
    if (t.contains('subscription') || t.contains('payment') || t.contains('rent')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.overdueRentIcon,
        iconColor: ConstColor.tenantIconColor,
        iconBg: ConstColor.tenantIconBg,
      );
    }
    if (t.contains('maintenance') || t.contains('issue')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.issuesTabIcon,
        iconColor: ConstColor.errorColor,
        iconBg: ConstColor.errorBg,
      );
    }
    if (t.contains('inspect')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.inspectionScheduled,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
      );
    }
    return const _NotificationStyle(
      icon: Icons.notifications_outlined,
      iconColor: ConstColor.primaryColor,
      iconBg: ConstColor.infoBg,
    );
  }

  static String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24 &&
        dt.day == now.day &&
        dt.month == now.month &&
        dt.year == now.year) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays == 1 ||
        (diff.inHours < 48 &&
            DateTime(now.year, now.month, now.day)
                    .difference(DateTime(dt.year, dt.month, dt.day))
                    .inDays ==
                1)) {
      return '1d ago';
    }
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }
}

class _NotificationStyle {
  final IconData? icon;
  final String? svgPath;
  final Color iconColor;
  final Color iconBg;

  const _NotificationStyle({
    this.icon,
    this.svgPath,
    required this.iconColor,
    required this.iconBg,
  });
}

class NotificationGroupModel {
  final String sectionLabel;
  final List<NotificationItemModel> items;

  const NotificationGroupModel({
    required this.sectionLabel,
    required this.items,
  });
}
