import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/contractor_tenant_list_controller.dart';

class ContractorTenantListScreen extends StatelessWidget {
  const ContractorTenantListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ContractorTenantListController>(
      init: ContractorTenantListController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Tenants",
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
                        hintText: "Search tenants...",
                        hintStyle: TextStyle(color: ConstColor.bodyColor, fontSize: 13.sp),
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: ConstColor.bodyColor, size: 20.sp),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Obx(
                    () {
                      if (controller.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final tenants = controller.tenants;

                      if (tenants.isEmpty) {
                        return Center(
                          child: CustomText(
                            title: "No tenants found",
                            textSize: 14.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        itemCount: tenants.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final item = tenants[index];
                          return GestureDetector(
                            onTap: () => controller.onTenantTap(item),
                            child: Container(
                              padding: EdgeInsets.all(12.r),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: ConstColor.dividerColor),
                              ),
                              child: Row(
                                children: [
                                  ProfileAvatar(
                                    url: item.profileImage,
                                    name: item.name,
                                    size: 48,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomText(
                                                title: item.name,
                                                textSize: 14.sp,
                                                fontWeight: FontWeight.w700,
                                                textColor: ConstColor.titleColor,
                                                maxLine: 1,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            Icon(Icons.verified, color: ConstColor.primaryColor, size: 14.sp),
                                          ],
                                        ),
                                        if (item.propertyName.isNotEmpty) ...[
                                          SizedBox(height: 2.h),
                                          CustomText(
                                            title: item.unitName.isNotEmpty
                                                ? '${item.propertyName} · ${item.unitName}'
                                                : item.propertyName,
                                            textSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            textColor: ConstColor.bodyColor,
                                            maxLine: 1,
                                          ),
                                        ],
                                        SizedBox(height: 6.h),
                                        Row(
                                          children: [
                                            CustomStatusChip(
                                              label: item.role,
                                              color: ConstColor.tenantIconColor,
                                              backgroundColor: ConstColor.tenantIconBg,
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