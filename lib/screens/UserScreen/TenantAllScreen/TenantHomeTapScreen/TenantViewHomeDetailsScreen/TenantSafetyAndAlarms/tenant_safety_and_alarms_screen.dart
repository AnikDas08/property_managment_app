import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../constant/const_color.dart';
import '../../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../../widget/text/custom_text.dart';
import 'Controller/tenant_safety_and_alarms_controller.dart';

class TenantSafetyAndAlarmsScreen extends StatelessWidget {
  const TenantSafetyAndAlarmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TenantSafetyAndAlarmsController>(
      init: TenantSafetyAndAlarmsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Safety & Alarms",
            showBack: true,
          ),
          body: SafeArea(
            child: controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : controller.alarms.isEmpty
                    ? Center(
                        child: CustomText(
                          title: "No safety alarms found",
                          textSize: 14.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                        itemCount: controller.alarms.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final item = controller.alarms[index];
                          return GestureDetector(
                            onTap: () => controller.showAlarmPopup(item),
                            child: Container(
                              padding: EdgeInsets.all(12.r),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: ConstColor.dividerColor),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(24.r),
                                    child: AppImage(
                                      path: item.imagePath,
                                      width: 48.r,
                                      height: 48.r,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          title: item.title,
                                          textSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          textColor: ConstColor.titleColor,
                                        ),
                                        SizedBox(height: 4.h),
                                        CustomText(
                                          title: item.location,
                                          textSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          textColor: ConstColor.bodyColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: ConstColor.dividerColor),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: CustomText(
                                      title: item.expiry,
                                      textSize: 11.sp,
                                      fontWeight: FontWeight.w500,
                                      textColor: ConstColor.bodyColor,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Icon(Icons.chevron_right_rounded, color: ConstColor.bodyColor, size: 20.sp),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        );
      },
    );
  }
}
