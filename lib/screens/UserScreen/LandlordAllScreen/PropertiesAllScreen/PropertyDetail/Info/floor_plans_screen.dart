// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/floor_plans_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../widget/action_sheet.dart';

class FloorPlansScreen extends GetView<PropertyDetailController> {
  const FloorPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.floorPlans,
        actions: [
          Center(
            child: Obx(() {
              if (controller.isUploadingFloorPlan.value ||
                  controller.isDeletingFloorPlan.value) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ConstColor.primaryColor,
                    ),
                  ),
                );
              }
              return GestureDetector(
                onTap: controller.addFloorPlan,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.white.withAlpha(80)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: ConstString.addFloorPlan,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final plans = controller.floorPlans;

          if (controller.isUploadingFloorPlan.value && plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                  SizedBox(height: 14.h),
                  CustomText(
                    title: 'Uploading floor plan...',
                    textSize: 13.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
            );
          }

          if (plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.dashboard_outlined,
                    size: 48.sp,
                    color: ConstColor.bodyColor.withAlpha(120),
                  ),
                  SizedBox(height: 12.h),
                  CustomText(
                    title: 'No floor plans uploaded yet',
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 4.h),
                  CustomText(
                    title: 'Upload floor plans and layouts for this property.',
                    textSize: 12.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                  SizedBox(height: 18.h),
                  GestureDetector(
                    onTap: controller.addFloorPlan,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: ConstColor.primaryColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                          SizedBox(width: 6.w),
                          CustomText(
                            title: 'Upload Floor Plan',
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (controller.isUploadingFloorPlan.value ||
                  controller.isDeletingFloorPlan.value)
                const LinearProgressIndicator(
                  color: ConstColor.primaryColor,
                  backgroundColor: ConstColor.infoBg,
                ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(16.r),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: plans.length,
                  itemBuilder: (context, index) {
                    final path = plans[index];
                    final isNetwork =
                        path.startsWith('http') || path.startsWith('/');
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          GestureDetector(
                            onTap: () => _showFullScreenImage(context, path),
                            child: AppImage(
                              url: isNetwork ? path : null,
                              filePath: isNetwork ? null : path,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 6.h,
                            right: 6.w,
                            child: GestureDetector(
                              onTap: () => CustomActionSheet.show([
                                ActionSheetItem(
                                  label: 'View Full Screen',
                                  icon: Icons.fullscreen_rounded,
                                  onTap: () =>
                                      _showFullScreenImage(context, path),
                                ),
                                ActionSheetItem(
                                  label: ConstString.removeFloorPlan,
                                  icon: Icons.delete_outline_rounded,
                                  color: ConstColor.errorColor,
                                  onTap: () =>
                                      controller.confirmDeleteFloorPlan(path),
                                ),
                              ]),
                              child: CircleAvatar(
                                radius: 14.r,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 16.sp,
                                  color: ConstColor.titleColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String photoUrl) {
    if (photoUrl.isEmpty) return;
    final isNetwork = photoUrl.startsWith('http://') ||
        photoUrl.startsWith('https://') ||
        photoUrl.startsWith('/uploads') ||
        photoUrl.startsWith('/');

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
          title: CustomText(
            title: ConstString.floorPlans,
            textSize: 16.sp,
            fontWeight: FontWeight.w700,
            textColor: Colors.white,
          ),
        ),
        body: Center(
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: AppImage(
              url: isNetwork ? photoUrl : null,
              filePath: !isNetwork ? photoUrl : null,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
