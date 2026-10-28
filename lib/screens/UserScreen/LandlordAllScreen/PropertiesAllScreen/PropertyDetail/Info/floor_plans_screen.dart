// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/floor_plans_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/widget/action_sheet.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';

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
            child: GestureDetector(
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
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final plans = controller.property.value?.floorPlanUrls ?? [];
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
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
            );
          }
          return GridView.builder(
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
                    AppImage(
                      url: isNetwork ? path : null,
                      filePath: isNetwork ? null : path,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 6.h,
                      right: 6.w,
                      child: GestureDetector(
                        onTap: () => CustomActionSheet.show([
                          ActionSheetItem(
                            label: ConstString.removeFloorPlan,
                            icon: Icons.delete_outline_rounded,
                            color: ConstColor.errorColor,
                            onTap: () => controller.removeFloorPlan(index),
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
          );
        }),
      ),
    );
  }
}
