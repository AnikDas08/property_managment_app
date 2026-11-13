import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/text/custom_text.dart';
import '../Widget/conversation_tile.dart';
import 'Controller/messages_list_screen_controller.dart';

class MessagesListScreen extends StatelessWidget {
  const MessagesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MessagesListScreenController>(
      init: MessagesListScreenController(),
      global: true,
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  controller.isContractor
                      ? const _ContractorHeader()
                      : Padding(
                          padding: EdgeInsets.only(top: 12.h, bottom: 4.h),
                          child: CustomText(
                            title: 'Messages',
                            textSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                          ),
                        ),
                  SizedBox(height: 12.h),
                  _SearchBar(onChanged: controller.onSearchChanged),
                  SizedBox(height: 4.h),
                  Expanded(
                    child: Obx(() {
                      // Touch RxList so preview/sort updates rebuild the list.
                      final _ = controller.allConversations.length;
                      if (controller.isLoading.value &&
                          controller.allConversations.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: ConstColor.primaryColor,
                          ),
                        );
                      }

                      final list = controller.conversations;
                      if (list.isEmpty) {
                        return Center(
                          child: CustomText(
                            title: 'No messages yet',
                            textSize: 14.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: ConstColor.primaryColor,
                        onRefresh: controller.fetchChats,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: list.length,
                          itemBuilder: (_, index) {
                            final conversation = list[index];
                            return ConversationTile(
                              conversation: conversation,
                              onTap: () =>
                                  controller.onOpenConversation(conversation),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContractorHeader extends StatelessWidget {
  const _ContractorHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.menu_rounded, size: 24.sp, color: ConstColor.titleColor),
          SizedBox(height: 10.h),
          CustomText(
            title: 'Messages',
            textSize: 22.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 20.sp, color: ConstColor.bodyColor),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: TextStyle(fontSize: 14.sp, color: ConstColor.titleColor),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search messages...',
                hintStyle:
                    TextStyle(fontSize: 14.sp, color: ConstColor.bodyColor),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
