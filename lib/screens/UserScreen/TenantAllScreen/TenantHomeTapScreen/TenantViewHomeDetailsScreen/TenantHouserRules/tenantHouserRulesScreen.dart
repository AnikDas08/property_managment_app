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
        child: Obx(
          () => ListView(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    controller.houseRulesList.length,
                    (index) {
                      final isLast = index == controller.houseRulesList.length - 1;
                      return Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 16.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: '${index + 1}. ',
                              textSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              textColor: ConstColor.bodyColor,
                            ),
                            Expanded(
                              child: CustomText(
                                title: controller.houseRulesList[index],
                                textSize: 13.sp,
                                fontWeight: FontWeight.w400,
                                textColor: ConstColor.titleColor,
                                textHeight: 1.4,
                                maxLine: 10,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
