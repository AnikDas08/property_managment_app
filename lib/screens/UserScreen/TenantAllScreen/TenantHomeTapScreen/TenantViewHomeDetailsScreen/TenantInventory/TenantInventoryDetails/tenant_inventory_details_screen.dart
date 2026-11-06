import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../constant/const_color.dart';
import '../../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../../widget/text/custom_text.dart';
import 'Controller/tenant_inventory_details_controller.dart';

class TenantInventoryDetailsScreen extends StatelessWidget {
  const TenantInventoryDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TenantInventoryDetailsController>(
      init: TenantInventoryDetailsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: GlobalAppBar(
            title: controller.category.title,
            showBack: true,
          ),
          body: SafeArea(
            child: controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : controller.items.isEmpty
                    ? Center(
                        child: CustomText(
                          title: "No items found in this room",
                          textSize: 14.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                        child: Container(
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: ConstColor.dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                title: "ITEMS & FIXTURES",
                                textSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                textColor: ConstColor.bodyColor,
                                letterSpacing: 0.5,
                              ),
                              SizedBox(height: 16.h),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: controller.items.length,
                                separatorBuilder: (context, index) => Divider(height: 32.h, color: ConstColor.dividerColor),
                                itemBuilder: (context, index) {
                                  final item = controller.items[index];
                                  return GestureDetector(
                                    onTap: () => controller.showImagePopup(item),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(20.r),
                                          child: AppImage(
                                            path: item.imagePath,
                                            width: 40.r,
                                            height: 40.r,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: CustomText(
                                            title: item.name,
                                            textSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            textColor: ConstColor.titleColor,
                                          ),
                                        ),
                                        CustomText(
                                          title: 'Qty: ${item.quantity}',
                                          textSize: 12.sp,
                                          fontWeight: FontWeight.w500,
                                          textColor: ConstColor.bodyColor,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
          ),
        );
      },
    );
  }
}
