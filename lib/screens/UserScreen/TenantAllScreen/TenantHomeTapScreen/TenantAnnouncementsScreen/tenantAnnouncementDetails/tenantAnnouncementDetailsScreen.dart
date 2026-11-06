import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantAnnouncementDetailsController.dart';

class TenantAnnouncementDetailsScreen
    extends GetView<TenantAnnouncementDetailsController> {
  const TenantAnnouncementDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantAnnouncementDetailsController>()) {
      Get.put(TenantAnnouncementDetailsController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.announcementDetails,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final announcement = controller.announcement.value;
          final hasImage =
              announcement.imageUrl != null && announcement.imageUrl!.isNotEmpty;

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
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
                    //=========Author Header=========//
                    Row(
                      children: [
                        announcement.authorProfileImage != null &&
                                announcement.authorProfileImage!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(19.r),
                                child: AppImage(
                                  path: announcement.authorProfileImage,
                                  width: 38.r,
                                  height: 38.r,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                width: 38.r,
                                height: 38.r,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEFF6FF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.campaign_rounded,
                                  size: 20.sp,
                                  color: ConstColor.primaryColor,
                                ),
                              ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                title: announcement.authorName,
                                textSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                textColor: ConstColor.titleColor,
                              ),
                              SizedBox(height: 2.h),
                              CustomText(
                                title: announcement.authorSubtitle,
                                textSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                textColor: ConstColor.bodyColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    //=========Optional Image Section=========//
                    if (hasImage) ...[
                      SizedBox(height: 14.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: AppImage(
                          path: announcement.imageUrl,
                          width: double.infinity,
                          height: 180.h,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],

                    SizedBox(height: 14.h),

                    //=========Title & Date=========//
                    CustomText(
                      title: announcement.title,
                      textSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 13.sp,
                          color: ConstColor.bodyColor,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          title:
                              '${ConstString.publishedOnPrefix} ${announcement.dateLabel}',
                          textSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    //=========Body Content Box=========//
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: CustomText(
                        title: announcement.description,
                        textSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.titleColor,
                        textHeight: 1.4,
                        maxLine: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
