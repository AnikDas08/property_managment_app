// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/nid_document_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/property_detail_model.dart';

class NidDocumentScreen extends GetView<PropertyDetailController> {
  const NidDocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tenant = controller.selectedTenant.value;
      if (tenant == null) return const Scaffold(body: SizedBox.shrink());

      final hasNidPhoto = tenant.nidPhoto != null &&
          tenant.nidPhoto!.isNotEmpty &&
          !tenant.nidPhoto!.toLowerCase().contains("null");

      final isNetwork = hasNidPhoto &&
          (tenant.nidPhoto!.startsWith('http://') ||
              tenant.nidPhoto!.startsWith('https://') ||
              tenant.nidPhoto!.startsWith('/uploads') ||
              tenant.nidPhoto!.startsWith('/'));

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: ConstString.nidTitle),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              // Tenant NID Info Card
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: ConstColor.dividerColor),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: tenant.avatarUrl != null &&
                              tenant.avatarUrl!.isNotEmpty
                          ? AppImage(
                              url: tenant.avatarUrl,
                              width: 64.r,
                              height: 76.r,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 64.r,
                              height: 76.r,
                              color: ConstColor.primaryColor.withAlpha(20),
                              child: Icon(
                                Icons.badge_outlined,
                                size: 32.sp,
                                color: ConstColor.primaryColor,
                              ),
                            ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CustomText(
                                title: 'PHOTO ID / NID',
                                textSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                textColor: ConstColor.primaryColor,
                                letterSpacing: 0.5,
                              ),
                              const Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: hasNidPhoto
                                      ? ConstColor.tenantIconBg
                                      : ConstColor.errorBg,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: CustomText(
                                  title: hasNidPhoto ? 'On File' : 'Pending',
                                  textSize: 10.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: hasNidPhoto
                                      ? ConstColor.tenantIconColor
                                      : ConstColor.errorColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          CustomText(
                            title: tenant.fullName,
                            textSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                            maxLine: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            title: '${ConstString.documentNo} ${tenant.nid}',
                            textSize: 12.sp,
                            textColor: ConstColor.bodyColor,
                            maxLine: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            title: tenant.nidProofFileName,
                            textSize: 11.sp,
                            textColor: ConstColor.bodyColor.withAlpha(160),
                            maxLine: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // NID Photo Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    title: 'NID Document Photo',
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  if (hasNidPhoto)
                    CustomText(
                      title: 'Tap image to zoom',
                      textSize: 11.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                ],
              ),
              SizedBox(height: 8.h),

              // NID Document Preview Image
              if (hasNidPhoto)
                GestureDetector(
                  onTap: () => _showFullScreenImage(context, tenant),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: ConstColor.dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 220.h,
                          color: Colors.grey.shade50,
                          child: AppImage(
                            url: isNetwork ? tenant.nidPhoto : null,
                            filePath: !isNetwork ? tenant.nidPhoto : null,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          bottom: 10.h,
                          right: 10.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(160),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.fullscreen_rounded,
                                  size: 16.sp,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4.w),
                                CustomText(
                                  title: 'View full size',
                                  textSize: 11.sp,
                                  textColor: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        size: 48.sp,
                        color: ConstColor.bodyColor.withAlpha(100),
                      ),
                      SizedBox(height: 10.h),
                      CustomText(
                        title: 'No NID photo uploaded',
                        textSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                      ),
                      SizedBox(height: 4.h),
                      CustomText(
                        title:
                            'This tenant has not uploaded an NID photo yet. You can still download the verified NID PDF document below.',
                        textSize: 12.sp,
                        textColor: ConstColor.bodyColor,
                        textAlign: TextAlign.center,
                        maxLine: 3,
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 20.h),

              // Download Button - always active
              CustomElevatedButton(
                onPressed: !controller.isDownloadingNid.value
                    ? () => controller.downloadNidDocument(tenant)
                    : null,
                icon: controller.isDownloadingNid.value
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        Icons.download_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                child: CustomText(
                  title: controller.isDownloadingNid.value
                      ? 'Downloading...'
                      : (hasNidPhoto
                          ? 'Download NID Picture / PDF'
                          : 'Download NID Verification PDF'),
                  textColor: Colors.white,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showFullScreenImage(BuildContext context, TenantDetailModel tenant) {
    final photo = tenant.nidPhoto;
    if (photo == null || photo.isEmpty) return;

    final isNetwork = photo.startsWith('http://') ||
        photo.startsWith('https://') ||
        photo.startsWith('/uploads') ||
        photo.startsWith('/');

    Get.dialog(
      Scaffold(
        backgroundColor: Colors.black.withAlpha(240),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                title: tenant.fullName,
                textSize: 15.sp,
                fontWeight: FontWeight.w700,
                textColor: Colors.white,
              ),
              CustomText(
                title: 'NID Document · ${tenant.nid}',
                textSize: 11.sp,
                textColor: Colors.white70,
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.download_rounded, color: Colors.white),
              onPressed: () => controller.downloadNidDocument(tenant),
            ),
          ],
        ),
        body: Center(
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: AppImage(
              url: isNetwork ? photo : null,
              filePath: !isNetwork ? photo : null,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
      useSafeArea: true,
    );
  }
}
