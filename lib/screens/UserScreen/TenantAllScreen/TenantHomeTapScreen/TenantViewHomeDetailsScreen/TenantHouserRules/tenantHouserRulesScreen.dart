import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantHouserRulesController.dart';

class TenantHouserRulesScreen extends GetView<TenantHouserRulesController> {
  const TenantHouserRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantHouserRulesController>()) {
      Get.put(TenantHouserRulesController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.houseRulesTitle,
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (controller.propertyId.value.isNotEmpty) {
              await controller.fetchHouseRules(controller.propertyId.value);
            }
          },
          child: Obx(
            () => controller.isLoading.value
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 200.h),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      Container(
                        padding: EdgeInsets.all(18.r),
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
                        child: controller.houseRulesRaw.value.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24.h),
                                  child: CustomText(
                                    title: "No house rules available",
                                    textSize: 14.sp,
                                    textColor: ConstColor.bodyColor,
                                  ),
                                ),
                              )
                            : CustomText(
                                title: controller.houseRulesRaw.value
                                    .replaceAll('*', '\n• '),
                                textSize: 13.sp,
                                fontWeight: FontWeight.w400,
                                textColor: ConstColor.titleColor,
                                textHeight: 1.5,
                                maxLine: 100,
                              ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
