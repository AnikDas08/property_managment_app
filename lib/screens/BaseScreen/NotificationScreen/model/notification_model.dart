import 'package:flutter/material.dart';
import '../../../../constant/app_api_url.dart';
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
  final String? senderName;
  final String? senderProfileImage;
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
    this.senderName,
    this.senderProfileImage,
    this.createdAt,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal();
    final type = json['type']?.toString() ?? '';
    final refModel = json['referenceModel']?.toString();
    final style = _styleForType(type, refModel, json['title']?.toString());

    String? referenceId;
    final ref = json['referenceId'];
    if (ref is Map) {
      referenceId = ref['_id']?.toString() ?? ref['id']?.toString();
    } else if (ref != null) {
      referenceId = ref.toString();
    }

    String? senderName;
    String? senderProfileImage;
    final sender = json['sender'];
    if (sender is Map) {
      senderName = sender['name']?.toString();
      final pImg = sender['profileImage']?.toString();
      if (pImg != null && pImg.isNotEmpty && !pImg.toLowerCase().contains('null')) {
        senderProfileImage = AppApiUrl.resolveImageUrl(pImg);
      }
    }

    final title = json['title']?.toString() ?? json['heading']?.toString() ?? 'Notification';
    final subtitle = json['text']?.toString() ??
        json['message']?.toString() ??
        json['subtitle']?.toString() ??
        json['body']?.toString() ??
        '';

    final isRead = (json['read'] == true || json['isRead'] == true);

    return NotificationItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      icon: style.icon,
      svgPath: style.svgPath,
      iconColor: style.iconColor,
      iconBg: style.iconBg,
      title: title,
      subtitle: subtitle,
      time: _formatTime(createdAt),
      isUnread: !isRead,
      type: type,
      referenceModel: refModel,
      referenceId: referenceId,
      senderName: senderName,
      senderProfileImage: senderProfileImage,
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
      senderName: senderName,
      senderProfileImage: senderProfileImage,
      createdAt: createdAt,
    );
  }

  static _NotificationStyle _styleForType(String type, String? referenceModel, String? title) {
    final t = type.toLowerCase();
    final ref = (referenceModel ?? '').toLowerCase();
    final titleLower = (title ?? '').toLowerCase();

    if (t.contains('invoice') || titleLower.contains('invoice') || titleLower.contains('payment') || t.contains('payment')) {
      if (titleLower.contains('reject')) {
        return const _NotificationStyle(
          icon: Icons.error_outline_rounded,
          iconColor: ConstColor.errorColor,
          iconBg: ConstColor.errorBg,
        );
      }
      return const _NotificationStyle(
        icon: Icons.account_balance_wallet_outlined,
        iconColor: Color(0xFF16A34A),
        iconBg: Color(0xFFDCFCE7),
      );
    }

    if (t.contains('job') || t.contains('maintenance') || ref.contains('maintenance') || titleLower.contains('job') || t.contains('issue')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.issuesTabIcon,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
      );
    }

    if (t.contains('invitation') || titleLower.contains('invitation') || titleLower.contains('invite')) {
      return const _NotificationStyle(
        icon: Icons.person_add_alt_1_outlined,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
      );
    }

    if (t.contains('compliance') || t.contains('reminder') || ref.contains('smartreminder')) {
      return const _NotificationStyle(
        svgPath: ConstIcons.gasCertificateExpiryIcon,
        iconColor: ConstColor.contractorIconColor,
        iconBg: ConstColor.contractorIconBg,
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