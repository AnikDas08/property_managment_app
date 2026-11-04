// lib/screens/UserScreen/LandlordAllScreen/Contractors/invite_contractor_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/contractors_controller.dart';

class InviteContractorScreen extends GetView<ContractorsController> {
  const InviteContractorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: ConstString.inviteContractor),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              CustomText(
                title: ConstString.sendEmailInviteHint,
                textSize: 12.sp,
                textColor: ConstColor.bodyColor,
                maxLine: 2,
              ),
              SizedBox(height: 14.h),
              CustomTextFormField(
                fromTitle: 'Name',
                textController: controller.nameController,
                hintText: CustomText(
                  title: 'Contractor full name',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              CustomTextFormField(
                fromTitle: ConstString.companyName,
                textController: controller.companyNameController,
                hintText: CustomText(
                  title: ConstString.companyNameHint,
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              CustomTextFormField(
                fromTitle: ConstString.email,
                textController: controller.emailController,
                hintText: CustomText(
                  title: 'contractor@email.com',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              CustomTextFormField(
                fromTitle: ConstString.phone,
                textController: controller.phoneController,
                hintText: CustomText(
                  title: '+8801XXXXXXXXX',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
                keyboardType: TextInputType.phone,
              ),
              Container(
                margin: EdgeInsets.only(top: 8.h, bottom: 8.h),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: controller.isCustomPassword.value
                        ? ConstColor.primaryColor
                        : ConstColor.dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: controller.isCustomPassword.value
                          ? ConstColor.primaryColor
                          : ConstColor.bodyColor,
                      size: 20.sp,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: 'Custom Password',
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            title: controller.isCustomPassword.value
                                ? 'Set password (minimum 8 characters)'
                                : 'Default password will be used',
                            textSize: 11.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: controller.isCustomPassword.value,
                      activeTrackColor: ConstColor.primaryColor,
                      onChanged: (val) {
                        controller.isCustomPassword.value = val;
                        if (!val) {
                          controller.invitePasswordController.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (controller.isCustomPassword.value) ...[
                CustomTextFormField(
                  fromTitle: 'Contractor Password',
                  textController: controller.invitePasswordController,
                  obscureText: !controller.isPasswordVisible.value,
                  hintText: CustomText(
                    title: 'Enter at least 8 characters',
                    textColor: ConstColor.bodyColor,
                    textSize: 14.sp,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isPasswordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: ConstColor.bodyColor,
                      size: 20.sp,
                    ),
                    onPressed: controller.togglePasswordVisibility,
                  ),
                ),
                SizedBox(height: 6.h),
              ],
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    title: ConstString.tradeField,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  CustomText(
                    title: ConstString.selectMultipleIfApplicable,
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              if (controller.isLoadingTrades.value)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: ConstColor.primaryColor,
                    ),
                  ),
                )
              else if (controller.tradeOptions.isEmpty)
                CustomText(
                  title: 'No trades available',
                  textSize: 12.sp,
                  textColor: ConstColor.bodyColor,
                )
              else
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: controller.tradeOptions.map((trade) {
                    final isSelected =
                        controller.selectedTradeIds.contains(trade.id);
                    return GestureDetector(
                      onTap: () => controller.toggleTrade(trade.id),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ConstColor.primaryColor
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isSelected
                                ? ConstColor.primaryColor
                                : ConstColor.dividerColor,
                          ),
                        ),
                        child: CustomText(
                          title: trade.name,
                          textSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          textColor: isSelected
                              ? Colors.white
                              : ConstColor.titleColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              SizedBox(height: 24.h),
              CustomElevatedButton(
                onPressed: controller.isSendingInvite.value
                    ? null
                    : controller.sendInvite,
                child: controller.isSendingInvite.value
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : CustomText(
                        title: ConstString.sendInvite,
                        textColor: Colors.white,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
