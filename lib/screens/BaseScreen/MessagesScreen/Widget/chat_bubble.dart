import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/AppImage/app_image.dart';
import '../../../../widget/text/custom_text.dart';

class ChatMessageModel {
  final String id;
  final String text;
  final String? imageUrl;
  final String type;
  final String time;
  final bool isMe;
  final String? status;
  final DateTime? createdAt;
  final String? senderId;
  final String? senderName;

  const ChatMessageModel({
    this.id = '',
    required this.text,
    this.imageUrl,
    this.type = 'text',
    required this.time,
    this.isMe = false,
    this.status,
    this.createdAt,
    this.senderId,
    this.senderName,
  });

  factory ChatMessageModel.fromJson(
    Map<String, dynamic> json, {
    required String currentUserId,
    String? peerId,
    bool? forceIsMe,
  }) {
    Map<String, dynamic>? sender;
    String senderId = '';

    final rawSender = json['sender'];
    if (rawSender is Map) {
      sender = Map<String, dynamic>.from(rawSender);
      senderId = sender['_id']?.toString() ?? sender['id']?.toString() ?? '';
    } else if (rawSender != null) {
      senderId = rawSender.toString();
    }
    if (senderId.isEmpty) {
      senderId = json['senderId']?.toString() ??
          json['sender_id']?.toString() ??
          '';
    }

    bool isMe = forceIsMe ?? false;
    if (forceIsMe == null) {
      if (currentUserId.isNotEmpty && senderId.isNotEmpty) {
        isMe = senderId == currentUserId;
      } else if (peerId != null && peerId.isNotEmpty && senderId.isNotEmpty) {
        isMe = senderId != peerId;
      }
    }

    String? image = json['image']?.toString();
    if (image != null &&
        (image.isEmpty || image.toLowerCase().contains('null'))) {
      image = null;
    }

    final createdAt = DateTime.tryParse(
      json['createdAt']?.toString() ?? '',
    )?.toLocal();

    final read = json['read'] == true;
    String? status;
    if (isMe) {
      status = read ? 'Read' : 'Sent';
    }

    return ChatMessageModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      imageUrl: image,
      type: json['type']?.toString() ?? (image != null ? 'image' : 'text'),
      time: _formatTime(createdAt),
      isMe: isMe,
      status: status,
      createdAt: createdAt,
      senderId: senderId,
      senderName: sender?['name']?.toString(),
    );
  }

  static String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}

/// Reused for every message row inside Chat Detail screen.
class ChatBubble extends StatelessWidget {
  final ChatMessageModel message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final hasImage = message.imageUrl != null && message.imageUrl!.isNotEmpty;
    final hasText = message.text.trim().isNotEmpty;

    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.75.sw),
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: message.isMe ? ConstColor.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: AppImage(
                  url: message.imageUrl,
                  width: 0.6.sw,
                  height: 0.4.sw,
                  fit: BoxFit.cover,
                ),
              ),
              if (hasText) SizedBox(height: 8.h),
            ],
            if (hasText)
              CustomText(
                title: message.text,
                textSize: 13.sp,
                textColor:
                    message.isMe ? Colors.white : ConstColor.titleColor,
              ),
            if (!hasText && !hasImage)
              CustomText(
                title: 'Message unavailable',
                textSize: 13.sp,
                textColor: message.isMe
                    ? Colors.white.withAlpha(200)
                    : ConstColor.bodyColor,
              ),
            SizedBox(height: 4.h),
            CustomText(
              title: message.status != null
                  ? '${message.time} · ${message.status}'
                  : message.time,
              textSize: 10.sp,
              textColor: message.isMe
                  ? Colors.white.withAlpha(200)
                  : ConstColor.bodyColor,
            ),
          ],
        ),
      ),
    );
  }
}
