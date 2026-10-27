import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'Controller/assigned_properties_controller.dart';

class AssignedPropertiesScreen extends StatelessWidget {
  const AssignedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssignedPropertiesController>(
      init: AssignedPropertiesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Assigned Properties",
            showBack: true,
          ),
          body: SafeArea(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: controller.properties.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final property = controller.properties[index];
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Row(
                    children: [
                      CustomIconBadge(
                        icon: Icons.business_rounded,
                        iconColor: ConstColor.primaryColor,
                        backgroundColor: ConstColor.primaryColor.withValues(alpha: 0.1),
                        size: 40,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: property.title,
                              textSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.titleColor,
                            ),
                            SizedBox(height: 4.h),
                            CustomText(
                              title: property.addressAndUnits,
                              textSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              textColor: ConstColor.bodyColor,
                            ),
                          ],
                        ),
                      ),
                      CustomStatusChip(
                        label: property.status,
                        color: ConstColor.tenantIconColor,
                        backgroundColor: ConstColor.tenantIconBg,
                      ),
                    ],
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
