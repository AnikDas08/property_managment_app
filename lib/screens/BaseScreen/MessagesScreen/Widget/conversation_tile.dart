import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/text/custom_text.dart';
import 'chat_avatar.dart';

class ConversationModel {
  final String id;
  final String? avatarUrl;
  final bool isOnline;
  final bool isGroup;
  final String title;
  final String? tag;
  final List<String> subtitleLines;
  final String timestamp;
  final int unreadCount;
  final String? communicationType;
  final String? referenceId;
  final String? peerId;
  final String? peerRole;
  final DateTime? lastMessageAt;
  final Map<String, dynamic>? rawData;

  const ConversationModel({
    required this.id,
    this.avatarUrl,
    this.isOnline = false,
    this.isGroup = false,
    required this.title,
    this.tag,
    required this.subtitleLines,
    this.timestamp = '',
    this.unreadCount = 0,
    this.communicationType,
    this.referenceId,
    this.peerId,
    this.peerRole,
    this.lastMessageAt,
    this.rawData,
  });

  ConversationModel copyWith({
    String? id,
    String? avatarUrl,
    bool? isOnline,
    bool? isGroup,
    String? title,
    String? tag,
    List<String>? subtitleLines,
    String? timestamp,
    int? unreadCount,
    String? communicationType,
    String? referenceId,
    String? peerId,
    String? peerRole,
    DateTime? lastMessageAt,
    Map<String, dynamic>? rawData,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
      isGroup: isGroup ?? this.isGroup,
      title: title ?? this.title,
      tag: tag ?? this.tag,
      subtitleLines: subtitleLines ?? this.subtitleLines,
      timestamp: timestamp ?? this.timestamp,
      unreadCount: unreadCount ?? this.unreadCount,
      communicationType: communicationType ?? this.communicationType,
      referenceId: referenceId ?? this.referenceId,
      peerId: peerId ?? this.peerId,
      peerRole: peerRole ?? this.peerRole,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      rawData: rawData ?? this.rawData,
    );
  }

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final participants = (json['participants'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        const <Map<String, dynamic>>[];

    final peer = participants.isNotEmpty ? participants.first : null;
    final title = peer?['name']?.toString().trim().isNotEmpty == true
        ? peer!['name'].toString()
        : 'Chat';

    String? avatar = peer?['profileImage']?.toString();
    if (avatar != null &&
        (avatar.isEmpty || avatar.toLowerCase().contains('null'))) {
      avatar = null;
    }

    Map<String, dynamic>? lastMessage;
    final rawLast = json['lastMessage'] ??
        json['latestMessage'] ??
        json['last_message'];
    if (rawLast is Map) {
      lastMessage = Map<String, dynamic>.from(rawLast);
    } else if (json['messages'] is List) {
      final messages = (json['messages'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (messages.isNotEmpty) {
        lastMessage = messages.last;
      }
    }

    final text = lastMessage?['text']?.toString().trim() ??
        lastMessage?['message']?.toString().trim() ??
        lastMessage?['content']?.toString().trim() ??
        '';
    final rawImage = lastMessage?['image']?.toString() ?? '';
    final image = rawImage.isEmpty || rawImage.toLowerCase() == 'null'
        ? ''
        : rawImage;
    final type = lastMessage?['type']?.toString() ?? 'text';

    final String preview;
    if (text.isNotEmpty) {
      preview = text;
    } else if (image.isNotEmpty || type == 'image') {
      preview = 'Photo';
    } else if (lastMessage == null) {
      preview = 'No messages yet';
    } else {
      preview = 'No messages yet';
    }

    final createdAtRaw = lastMessage?['createdAt']?.toString() ??
        lastMessage?['updatedAt']?.toString() ??
        json['updatedAt']?.toString() ??
        json['createdAt']?.toString();
    final lastMessageAt = createdAtRaw != null && createdAtRaw.isNotEmpty
        ? DateTime.tryParse(createdAtRaw)?.toLocal()
        : null;

    final communicationType = json['communicationType']?.toString();
    // Tag = the other person's role (e.g. Landlord for a tenant). The chat's
    // communicationType is only the category, so use it as a fallback.
    final peerRole = peer?['role']?.toString();
    final tag = _tagForType(
      peerRole != null && peerRole.trim().isNotEmpty
          ? peerRole
          : communicationType,
    );

    final unread = (json['unreadCount'] as num?)?.toInt() ?? 0;

    return ConversationModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      avatarUrl: avatar,
      title: title,
      tag: tag,
      subtitleLines: [preview],
      timestamp: _formatTimestamp(lastMessageAt),
      unreadCount: unread,
      communicationType: communicationType,
      referenceId: json['referenceId']?.toString(),
      peerId: peer?['_id']?.toString() ?? peer?['id']?.toString(),
      peerRole: peerRole,
      lastMessageAt: lastMessageAt,
      isGroup: participants.length > 1,
      rawData: json,
    );
  }

  static String? _tagForType(String? type) {
    if (type == null || type.isEmpty) return null;
    switch (type.toLowerCase()) {
      case 'landlord':
        return 'Landlord';
      case 'tenant':
        return 'Tenant';
      case 'contractor':
        return 'Contractor';
      case 'job':
        return 'Job chat';
      default:
        final label = type.replaceAll('_', ' ');
        return label.isEmpty
            ? null
            : '${label[0].toUpperCase()}${label.substring(1)}';
    }
  }

  static String formatTimestamp(DateTime? dt) => _formatTimestamp(dt);

  static String _formatTimestamp(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final diffDays = today.difference(day).inDays;

    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final time = '$hour:$minute $ampm';

    if (diffDays == 0) return time;
    if (diffDays == 1) return 'Yesterday';
    if (diffDays < 7) return '${diffDays}d ago';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }
}

/// Reused for every row in Messages list (Landlord/Tenant + Contractor + New-message picker).
class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatAvatar(
              imageUrl: conversation.avatarUrl,
              name: conversation.title,
              isOnline: conversation.isOnline,
              isGroup: conversation.isGroup,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CustomText(
                          title: conversation.title,
                          textSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                          maxLine: 1,
                        ),
                      ),
                      if (conversation.tag != null) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: ConstColor.primaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: CustomText(
                            title: conversation.tag!,
                            textSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 3.h),
                  for (final line in conversation.subtitleLines)
                    Padding(
                      padding: EdgeInsets.only(bottom: 1.h),
                      child: CustomText(
                        title: line,
                        textSize: 12.sp,
                        textColor: ConstColor.bodyColor,
                        maxLine: 1,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  title: conversation.timestamp,
                  textSize: 11.sp,
                  textColor: ConstColor.bodyColor,
                ),
                SizedBox(height: 6.h),
                if (conversation.unreadCount > 0)
                  Container(
                    width: 18.w,
                    height: 18.w,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: ConstColor.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: CustomText(
                      title: '${conversation.unreadCount}',
                      textSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      textColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
