import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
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
    final controller = Get.put(AssignedPropertiesController());

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(
        title: "Assigned Properties",
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchAssignedProperties,
          color: ConstColor.primaryColor,
          backgroundColor: Colors.white,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final list = controller.properties;

            if (list.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 100.h),
                  Center(
                    child: CustomText(
                      title: "No assigned properties found.",
                      textSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: list.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final property = list[index];
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Row(
                    children: [
                      if (property.photoUrl != null && property.photoUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: AppImage(
                            path: property.photoUrl!,
                            width: 44.r,
                            height: 44.r,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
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
                              maxLine: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (property.landlordName != null && property.landlordName!.isNotEmpty) ...[
                              SizedBox(height: 4.h),
                              CustomText(
                                title: "Landlord: ${property.landlordName}",
                                textSize: 11.sp,
                                fontWeight: FontWeight.w500,
                                textColor: ConstColor.primaryColor,
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      CustomStatusChip(
                        label: property.status,
                        color: ConstColor.tenantIconColor,
                        backgroundColor: ConstColor.tenantIconBg,
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
