import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomDropdownField/custom_dropdown_field.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/CustomSegmentedToggle/custom_segmented_toggle.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantReportIssueController.dart';

class TenantReportIssueScreen extends GetView<TenantReportIssueController> {
  const TenantReportIssueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantReportIssueController>()) {
      Get.put(TenantReportIssueController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.logIssue,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
            children: [
              //=========Issue Title Field=========//
              CustomTextFormField(
                fromTitle: '${ConstString.issueTitle} *',
                textController: controller.titleController,
                hintText: CustomText(
                  title: ConstString.issueTitleHint,
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
                backgroundColor: Colors.white,
                borderRadius: 12,
              ),
              SizedBox(height: 12.h),

              //=========Issue Type Dropdown=========//
              if (controller.issueTypeOptionsList.isNotEmpty) ...[
                CustomDropdownField<IssueTypeOptionModel>(
                  label: ConstString.issueType,
                  value: controller.selectedIssueTypeOption.value,
                  hintText: ConstString.issueType,
                  items: controller.issueTypeOptionsList.map((type) {
                    return DropdownMenuItem<IssueTypeOptionModel>(
                      value: type,
                      child: CustomText(
                        title: type.name,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.titleColor,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      controller.selectedIssueTypeOption.value = val;
                    }
                  },
                ),
                SizedBox(height: 16.h),
              ],

              //=========Priority Segmented Toggle=========//
              CustomText(
                title: '${ConstString.priority} *',
                textSize: 13.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 6.h),
              CustomSegmentedToggle(
                selectedIndex: controller.selectedPriorityIndex.value,
                onChanged: controller.onPriorityChanged,
                selectedBgColor: ConstColor.primaryColor,
                selectedTextColor: Colors.white,
                selectedBorderColor: ConstColor.primaryColor,
                options: const [
                  SegmentedOption(
                    label: ConstString.low,
                    dotColor: Color(0xFF16A34A),
                  ),
                  SegmentedOption(
                    label: ConstString.medium,
                    dotColor: Color(0xFF2563EB),
                  ),
                  SegmentedOption(
                    label: ConstString.high,
                    dotColor: Color(0xFFDC2626),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              //=========Description Field=========//
              CustomTextFormField(
                fromTitle: '${ConstString.description} *',
                textController: controller.descriptionController,
                maxLine: 4,
                hintText: CustomText(
                  title: ConstString.descriptionHint,
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
                backgroundColor: Colors.white,
                borderRadius: 12,
              ),
              SizedBox(height: 16.h),

              //=========Photos & Videos Optional Header=========//
              CustomText(
                title: ConstString.photosVideosOptional,
                textSize: 13.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 8.h),

              //=========Media Items List & Upload Field=========//
              if (controller.mediaPaths.isNotEmpty) ...[
                SizedBox(
                  height: 80.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.mediaPaths.length,
                    separatorBuilder: (context, index) => SizedBox(width: 8.w),
                    itemBuilder: (context, index) {
                      final mediaPath = controller.mediaPaths[index];
                      final isAsset = mediaPath.startsWith('assets/');

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: AppImage(
                              path: isAsset ? mediaPath : null,
                              filePath: isAsset ? null : mediaPath,
                              width: 80.w,
                              height: 80.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: -4.r,
                            right: -4.r,
                            child: GestureDetector(
                              onTap: () => controller.onRemoveMedia(index),
                              child: Container(
                                padding: EdgeInsets.all(2.r),
                                decoration: const BoxDecoration(
                                  color: ConstColor.errorColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 12.h),
              ],

              // Empty Upload Field (Always shown so user can add more items)
              GestureDetector(
                onTap: controller.onAddMediaTap,
                child: _DashedUploadBox(),
              ),
              SizedBox(height: 24.h),

              //=========Submit Issue Button=========//
              CustomElevatedButton(
                height: 48,
                color: ConstColor.primaryColor,
                buttonBorderRadius: 12,
                icon: controller.isSubmitting.value
                    ? null
                    : Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => controller.onSubmitIssue(),
                child: controller.isSubmitting.value
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : CustomText(
                        title: ConstString.submitIssue,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedUploadBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFF93C5FD),
          width: 1.5,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 32.sp,
            color: ConstColor.primaryColor,
          ),
          SizedBox(height: 8.h),
          CustomText(
            title: ConstString.addPhotosOrVideos,
            textSize: 13.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.titleColor,
          ),
        ],
      ),
    );
  }
}
