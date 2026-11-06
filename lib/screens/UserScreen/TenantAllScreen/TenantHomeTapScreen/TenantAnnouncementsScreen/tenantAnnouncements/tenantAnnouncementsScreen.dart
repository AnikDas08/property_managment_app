import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantAnnouncementsController.dart';

class TenantAnnouncementsScreen extends GetView<TenantAnnouncementsController> {
  const TenantAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantAnnouncementsController>()) {
      Get.put(TenantAnnouncementsController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.announcements,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(
          () => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : controller.announcements.isEmpty
                  ? Center(
                      child: CustomText(
                        title: "No announcements found",
                        textSize: 14.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                      itemCount: controller.announcements.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final announcement = controller.announcements[index];
                        return _AnnouncementCardTile(
                          announcement: announcement,
                          onTap: () => controller.onAnnouncementTap(announcement),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}

class _AnnouncementCardTile extends StatelessWidget {
  const _AnnouncementCardTile({
    required this.announcement,
    required this.onTap,
  });

  final TenantAnnouncementModel announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage = announcement.imageUrl != null && announcement.imageUrl!.isNotEmpty;
    final isMaintenance = announcement.categoryLabel == ConstString.maintenance;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //=========Optional Image=========//
            if (hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(
                  path: announcement.imageUrl,
                  width: double.infinity,
                  height: 140.h,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: 12.h),
            ],

            //=========Category & Date Row=========//
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: isMaintenance ? const Color(0xFFEFF6FF) : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: CustomText(
                    title: announcement.categoryLabel,
                    textSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    textColor: isMaintenance ? ConstColor.primaryColor : const Color(0xFF16A34A),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 12.sp,
                      color: ConstColor.bodyColor,
                    ),
                    SizedBox(width: 4.w),
                    CustomText(
                      title: announcement.dateLabel,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),

            //=========Title & Teaser=========//
            CustomText(
              title: announcement.title,
              textSize: 15.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
            SizedBox(height: 4.h),
            CustomText(
              title: announcement.description,
              textSize: 13.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
              textHeight: 1.4,
              maxLine: 2,
            ),
            SizedBox(height: 12.h),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            SizedBox(height: 10.h),

            //=========Footer Row=========//
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    announcement.authorProfileImage != null &&
                            announcement.authorProfileImage!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: AppImage(
                              path: announcement.authorProfileImage,
                              width: 20.r,
                              height: 20.r,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            Icons.person_outline_rounded,
                            size: 14.sp,
                            color: ConstColor.bodyColor,
                          ),
                    SizedBox(width: 4.w),
                    CustomText(
                      title: announcement.authorName,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
                Row(
                  children: [
                    CustomText(
                      title: ConstString.readNotice,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.primaryColor,
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16.sp,
                      color: ConstColor.primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
