import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/contrutorScheduleVisitController.dart';

class ContrutorScheduleVisitScreen
    extends GetView<ContrutorScheduleVisitController> {
  const ContrutorScheduleVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ContrutorScheduleVisitController>()) {
      Get.put(ContrutorScheduleVisitController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.scheduleVisit,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(() {
          final job = controller.job.value;

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              //=========Job Summary Card=========//
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: job.title,
                            textSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 3.h),
                          CustomText(
                            title: job.address,
                            textSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            textColor: ConstColor.bodyColor,
                            maxLine: 1,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: CustomText(
                        title: job.refCode,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              //=========Form Fields Card=========//
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Visit Date
                    CustomTextFormField(
                      fromTitle: ConstString.visitDate,
                      textController: controller.dateController,
                      readOnly: true,
                      onTap: () => controller.onSelectDate(context),
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 18.sp,
                        color: ConstColor.bodyColor,
                      ),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                    SizedBox(height: 12.h),

                    // Visit Time
                    CustomTextFormField(
                      fromTitle: ConstString.visitTime,
                      textController: controller.timeController,
                      readOnly: true,
                      onTap: () => controller.onSelectTime(context),
                      suffixIcon: Icon(
                        Icons.access_time_rounded,
                        size: 18.sp,
                        color: ConstColor.bodyColor,
                      ),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                    SizedBox(height: 12.h),

                    // Message For Tenant
                    CustomTextFormField(
                      fromTitle: ConstString.messageForTenant,
                      textController: controller.messageController,
                      maxLine: 3,
                      hintText: CustomText(
                        title: ConstString.messageForTenantHint,
                        textSize: 13.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                    SizedBox(height: 20.h),

                    // Confirm Visit Button
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return CustomElevatedButton(
                        height: 48,
                        color: ConstColor.primaryColor,
                        buttonBorderRadius: 12,
                        onPressed: controller.onConfirmVisit,
                        child: CustomText(
                          title: ConstString.confirmVisit,
                          textSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          textColor: Colors.white,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
