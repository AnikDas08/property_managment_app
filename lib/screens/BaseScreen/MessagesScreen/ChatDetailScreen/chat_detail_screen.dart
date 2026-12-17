import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart'; // used by the three-dot menu
import 'package:get/get.dart';
// import 'package:imusa04_landlord_app/constant/const_icons.dart'; // used by the three-dot menu
import '../../../../constant/const_color.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import '../Widget/chat_avatar.dart';
import '../Widget/chat_bubble.dart';
import 'Controller/chat_detail_screen_controller.dart';

class ChatDetailScreen extends StatelessWidget {
  const ChatDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatDetailScreenController>(
      init: ChatDetailScreenController(),
      global: false,
      builder: (controller) {
        final conversation = controller.conversation;
        final String? addressLine =
        conversation.subtitleLines.length > 1 ? conversation.subtitleLines[1] : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: GlobalAppBar(
            centerWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChatAvatar(
                  imageUrl: conversation.avatarUrl,
                  name: conversation.title,
                  isOnline: conversation.isOnline,
                  isGroup: conversation.isGroup,
                  size: 36,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: conversation.title,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.titleColor,
                      ),
                      Row(
                        children: [
                          if (conversation.isOnline) ...[
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
                            ),
                            SizedBox(width: 4.w),
                            CustomText(title: 'Online', textSize: 11.sp, textColor: const Color(0xFF22C55E)),
                            if (addressLine != null)
                              CustomText(title: ' · ', textSize: 11.sp, textColor: ConstColor.bodyColor),
                          ],
                          if (addressLine != null)
                            CustomText(title: addressLine, textSize: 11.sp, textColor: ConstColor.bodyColor),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // Three-dot menu (mute / clear / delete) hidden for now — uncomment to restore.
//               PopupMenuButton<String>(
//                 onSelected: (value) {
//                   switch (value) {
//                     case 'mute':
//                       controller.onMuteNotifications();
//                       break;
//                     case 'clear':
//                       controller.onClearMessages();
//                       break;
//                     case 'delete':
//                       controller.onDeleteChat();
//                       break;
//                   }
//                 },
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16.r),
//                 ),
//                 color: Colors.white,
//                 elevation: 6,
//                 offset: Offset(0, 48.h),
//                 itemBuilder: (context) => [
//                   PopupMenuItem<String>(
//                     value: 'mute',
//                     height: 44.h,
//                     child: Row(
//                       children: [
//                         SvgPicture.asset(
//                           ConstIcons.muteNotificationIcon,
//                           width: 20.sp,
//                           height: 20.sp,
//                           colorFilter: ColorFilter.mode(ConstColor.primaryColor, BlendMode.srcIn),
//                         ),
//                         SizedBox(width: 12.w),
//                         CustomText(
//                           title: 'Mute notifications',
//                           textSize: 14.sp,
//                           fontWeight: FontWeight.w500,
//                           textColor: ConstColor.titleColor,
//                         ),
//                       ],
//                     ),
//                   ),
//                   PopupMenuItem<String>(
//                     value: 'clear',
//                     height: 44.h,
//                     child: Row(
//                       children: [
//                         SvgPicture.asset(
//                           ConstIcons.clearMessageIcon,
//                           width: 20.sp,
//                           height: 20.sp,
//                           colorFilter: ColorFilter.mode(ConstColor.primaryColor, BlendMode.srcIn),
//                         ),
//                         SizedBox(width: 12.w),
//                         CustomText(
//                           title: 'Clear message',
//                           textSize: 14.sp,
//                           fontWeight: FontWeight.w500,
//                           textColor: ConstColor.titleColor,
//                         ),
//                       ],
//                     ),
//                   ),
//                   PopupMenuItem<String>(
//                     value: 'delete',
//                     height: 44.h,
//                     child: Row(
//                       children: [
//                         Icon(Icons.delete_outline_rounded, size: 20.sp, color: ConstColor.errorColor),
//                         SizedBox(width: 12.w),
//                         CustomText(
//                           title: 'Delete chat',
//                           textSize: 14.sp,
//                           fontWeight: FontWeight.w500,
//                           textColor: ConstColor.errorColor,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//                 child: Container(
//                   width: 36.w,
//                   height: 36.w,
//                   alignment: Alignment.center,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF1F5F9),
//                     borderRadius: BorderRadius.circular(10.r),
//                   ),
//                   child: Icon(Icons.more_vert_rounded, size: 18.sp, color: ConstColor.titleColor),
//                 ),
//               ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.messages.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: ConstColor.primaryColor,
                      ),
                    );
                  }

                  if (controller.messages.isEmpty) {
                    return Center(
                      child: CustomText(
                        title: 'No messages yet',
                        textSize: 14.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: controller.scrollController,
                    reverse: true,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    itemCount: controller.messages.length,
                    itemBuilder: (_, index) {
                      return ChatBubble(
                        message: controller.messages[index],
                      );
                    },
                  );
                }),
              ),
              Obx(() {
                final pendingPath = controller.pendingImagePath.value;
                return _MessageInputBar(
                  controller: controller.messageController,
                  onSend: controller.onSend,
                  onAttach: controller.pickImage,
                  pendingImagePath: pendingPath,
                  onClearImage: controller.clearPendingImage,
                  isSending: controller.isSending.value,
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _MessageInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onClearImage;
  final String? pendingImagePath;
  final bool isSending;

  const _MessageInputBar({
    required this.controller,
    required this.onSend,
    required this.onAttach,
    required this.onClearImage,
    this.pendingImagePath,
    this.isSending = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPendingImage =
        pendingImagePath != null && pendingImagePath!.isNotEmpty;

    return Padding(
      padding: EdgeInsets.all(12.w),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasPendingImage) ...[
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.file(
                      File(pendingImagePath!),
                      width: 72.w,
                      height: 72.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: -6,
                    right: -6,
                    child: InkWell(
                      onTap: isSending ? null : onClearImage,
                      child: Container(
                        width: 22.w,
                        height: 22.w,
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 14.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
            ],
            Row(
              children: [
                InkWell(
                  onTap: isSending ? null : onAttach,
                  child: Icon(
                    Icons.attach_file_rounded,
                    size: 22.sp,
                    color: ConstColor.bodyColor,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: TextField(
                      controller: controller,
                      enabled: !isSending,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: ConstColor.titleColor,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: ConstColor.bodyColor,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                InkWell(
                  onTap: isSending ? null : onSend,
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ConstColor.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: isSending
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            size: 18.sp,
                            color: Colors.white,
                          ),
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