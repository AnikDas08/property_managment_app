import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/contrutorInvoiceSubmissionController.dart';

class ContrutorInvoiceSubmissionScreen
    extends GetView<ContrutorInvoiceSubmissionController> {
  const ContrutorInvoiceSubmissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ContrutorInvoiceSubmissionController>()) {
      Get.put(ContrutorInvoiceSubmissionController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.invoiceAndSubmission,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(() {
          final job = controller.job.value;

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              //=========Total Payout Summary Card=========//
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
                    CustomText(
                      title: ConstString.totalPayoutUpper,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.bodyColor,
                      letterSpacing: 0.5,
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      title:
                          '£${controller.amountController.text.isEmpty ? '150.00' : controller.amountController.text}',
                      textSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      title: '${job.title} · ${job.refCode}',
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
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
                    // Invoice Amount
                    CustomTextFormField(
                      fromTitle: ConstString.invoiceAmountLabel,
                      textController: controller.amountController,
                      numeric: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                    SizedBox(height: 12.h),

                    // Notes / Breakdown
                    CustomTextFormField(
                      fromTitle: ConstString.notesBreakdownOptional,
                      textController: controller.notesController,
                      maxLine: 3,
                      hintText: CustomText(
                        title: ConstString.partsOrLabourBreakdownHint,
                        textSize: 13.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                    SizedBox(height: 16.h),

                    // Certificates Section
                    CustomText(
                      title: ConstString.certificatesLabel,
                      textSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: CustomText(
                            title: controller.uploadedCertName.value.isNotEmpty
                                ? controller.uploadedCertName.value
                                : ConstString.gasOrSafetyCertHint,
                            textSize: 12.sp,
                            fontWeight: controller.uploadedCertName.value.isNotEmpty
                                ? FontWeight.w600
                                : FontWeight.w400,
                            textColor: controller.uploadedCertName.value.isNotEmpty
                                ? ConstColor.primaryColor
                                : ConstColor.bodyColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: controller.onUploadCertificate,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.upload_rounded,
                                  size: 14.sp,
                                  color: ConstColor.primaryColor,
                                ),
                                SizedBox(width: 4.w),
                                CustomText(
                                  title: ConstString.upload,
                                  textSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    // Submit For Approval Button
                    Obx(() {
                      if (controller.isSubmitting.value) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return CustomElevatedButton(
                        height: 48,
                        color: ConstColor.primaryColor,
                        buttonBorderRadius: 12,
                        onPressed: controller.onSubmitForApproval,
                        child: CustomText(
                          title: ConstString.submitForApproval,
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
