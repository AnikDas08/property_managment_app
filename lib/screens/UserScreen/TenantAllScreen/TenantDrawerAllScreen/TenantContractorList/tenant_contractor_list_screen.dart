import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/AppLoader/app_loader.dart';
import 'Controller/tenant_contractor_list_controller.dart';

class TenantContractorListScreen extends StatelessWidget {
  const TenantContractorListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TenantContractorListController>(
      init: TenantContractorListController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Contractors",
            showBack: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: ConstColor.dividerColor),
                    ),
                    child: TextField(
                      controller: controller.searchController,
                      decoration: InputDecoration(
                        hintText: "Search tenants...", // According to screenshot
                        hintStyle: TextStyle(color: ConstColor.bodyColor, fontSize: 13.sp),
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: ConstColor.bodyColor, size: 20.sp),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: controller.isLoading
                      ? const Center(child: AppLoader())
                      : controller.contractors.isEmpty
                          ? Center(
                              child: CustomText(
                                title: "No Contractors Found",
                                textColor: ConstColor.bodyColor,
                                textSize: 14.sp,
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              itemCount: controller.contractors.length,
                              separatorBuilder: (context, index) => SizedBox(height: 12.h),
                              itemBuilder: (context, index) {
                                final item = controller.contractors[index];
                                return GestureDetector(
                                  onTap: () => controller.onContractorTap(item),
                                  child: Container(
                                    padding: EdgeInsets.all(12.r),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(color: ConstColor.dividerColor),
                                    ),
                                    child: Row(
                                      children: [
                                        Stack(
                                          children: [
                                            ClipOval(
                                              child: AppImage(
                                                path: item.profileImage,
                                                width: 48.r,
                                                height: 48.r,
                                                fit: BoxFit.cover,
                                                name: item.name,
                                                fallbackIcon: Icons.person_outline,
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 0,
                                              right: 0,
                                              child: Container(
                                                width: 12.r,
                                                height: 12.r,
                                                decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: Colors.white, width: 2),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  CustomText(
                                                    title: item.name,
                                                    textSize: 14.sp,
                                                    fontWeight: FontWeight.w700,
                                                    textColor: ConstColor.titleColor,
                                                  ),
                                                  SizedBox(width: 4.w),
                                                  Icon(Icons.verified, color: ConstColor.primaryColor, size: 14.sp),
                                                ],
                                              ),
                                              SizedBox(height: 6.h),
                                              Row(
                                                children: [
                                                  if (item.role.isNotEmpty) ...[
                                                    CustomStatusChip(
                                                      label: item.role,
                                                      color: ConstColor.contractorIconColor,
                                                      backgroundColor: ConstColor.contractorIconBg,
                                                    ),
                                                    SizedBox(width: 8.w),
                                                  ],
                                                  Icon(Icons.star, color: Colors.amber, size: 14.sp),
                                                  SizedBox(width: 2.w),
                                                  CustomText(
                                                    title: item.rating.toStringAsFixed(1),
                                                    textSize: 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                    textColor: ConstColor.titleColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => controller.onMessageTap(item),
                                          child: Container(
                                            padding: EdgeInsets.all(8.r),
                                            decoration: BoxDecoration(
                                              border: Border.all(color: ConstColor.dividerColor),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(Icons.chat_bubble_outline_rounded, color: ConstColor.primaryColor, size: 18.sp),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
