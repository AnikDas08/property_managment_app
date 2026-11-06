import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../constant/const_color.dart';
import '../../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../../widget/text/custom_text.dart';
import 'Controller/tenant_inventory_list_controller.dart';

class TenantInventoryListScreen extends StatelessWidget {
  const TenantInventoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TenantInventoryListController>(
      init: TenantInventoryListController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Inventory",
            showBack: true,
          ),
          body: SafeArea(
            child: controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : controller.categories.isEmpty
                    ? Center(
                        child: CustomText(
                          title: "No inventory rooms found",
                          textSize: 14.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                        itemCount: controller.categories.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final category = controller.categories[index];
                          return GestureDetector(
                            onTap: () => controller.onCategoryTap(category),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: ConstColor.dividerColor),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44.r,
                                    height: 44.r,
                                    decoration: BoxDecoration(
                                      color: ConstColor.primaryColor.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(category.icon, color: ConstColor.primaryColor, size: 20.sp),
                                  ),
                                  SizedBox(width: 16.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          title: category.title,
                                          textSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          textColor: ConstColor.titleColor,
                                        ),
                                        SizedBox(height: 4.h),
                                        CustomText(
                                          title: category.subtitle,
                                          textSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          textColor: ConstColor.bodyColor,
                                        ),
                                      ],
                                    ),
                                  ),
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
