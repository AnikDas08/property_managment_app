import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/TenantServicesMetersDetailsController.dart';

class TenantServicesMetersDetailsScreen
    extends GetView<TenantServicesMetersDetailsController> {
  const TenantServicesMetersDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantServicesMetersDetailsController>()) {
      Get.put(TenantServicesMetersDetailsController());
    }

    return Obx(() {
      final category = controller.category.value;

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: category.title,
          showBack: true,
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(6),
                      blurRadius: 8.r,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //=========Detail Header Image=========//
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: AppImage(
                        path: category.detailImageUrl,
                        width: double.infinity,
                        height: 160.h,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    //=========Detail Key-Value Rows=========//
                    ...List.generate(category.details.length, (index) {
                      final detail = category.details[index];
                      final isLast = index == category.details.length - 1;

                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  title: detail.label,
                                  textSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  textColor: ConstColor.bodyColor,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: CustomText(
                                    title: detail.value,
                                    textSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    textColor: ConstColor.titleColor,
                                    textAlign: TextAlign.right,
                                    maxLine: 6, // Bins can list up to 5 lines
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            const Divider(
                              color: Color(0xFFF1F5F9),
                              height: 1,
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
