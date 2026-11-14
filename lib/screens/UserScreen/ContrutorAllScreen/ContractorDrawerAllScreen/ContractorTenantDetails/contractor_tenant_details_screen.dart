import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/contractor_tenant_details_controller.dart';

class ContractorTenantDetailsScreen extends StatelessWidget {
  const ContractorTenantDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ContractorTenantDetailsController>(
      init: ContractorTenantDetailsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Tenant",
            showBack: true,
          ),
          body: SafeArea(
            child: Obx(
              () => controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                      children: [
                        _buildProfileCard(controller),
                        SizedBox(height: 16.h),
                        _buildContactDetailsCard(controller),
                        if (controller.tenant.value.propertyName.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          _buildPropertyCard(controller),
                        ],
                        if (controller.tenant.value.landlordName.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          _buildLandlordCard(controller),
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(ContractorTenantDetailsController controller) {
    final item = controller.tenant.value;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ProfileAvatar(
                url: item.profileImage,
                name: item.name,
                size: 56,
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
                            textSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                            maxLine: 1,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.verified, color: ConstColor.primaryColor, size: 16.sp),
                      ],
                    ),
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
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.onCallTap,
                  icon: Icon(Icons.call_outlined, size: 16.sp, color: ConstColor.titleColor),
                  label: CustomText(
                    title: ConstString.call,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: ConstColor.dividerColor),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 1,
                child: CustomElevatedButton(
                  onPressed: controller.onMessageTap,
                  color: ConstColor.primaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 16.sp),
                      SizedBox(width: 8.w),
                      CustomText(
                        title: "Message",
                        textSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetailsCard(ContractorTenantDetailsController controller) {
    final item = controller.tenant.value;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: "CONTACT DETAILS",
            textSize: 11.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.bodyColor,
            letterSpacing: 0.5,
          ),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: controller.onCallTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.phone_outlined, color: ConstColor.primaryColor, size: 16.sp),
                    SizedBox(width: 8.w),
                    CustomText(
                      title: "Phone",
                      textSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
                CustomText(
                  title: item.phone.isNotEmpty ? item.phone : "Not provided",
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.titleColor,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.email_outlined, color: ConstColor.primaryColor, size: 16.sp),
                  SizedBox(width: 8.w),
                  CustomText(
                    title: "Email",
                    textSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
              Expanded(
                child: CustomText(
                  title: item.email.isNotEmpty ? item.email : "Not provided",
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.titleColor,
                  textAlign: TextAlign.right,
                  maxLine: 1,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          CustomText(
            title: "Tap phone number to call directly",
            textSize: 11.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.bodyColor,
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(ContractorTenantDetailsController controller) {
    final item = controller.tenant.value;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: "PROPERTY & UNIT",
            textSize: 11.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.bodyColor,
            letterSpacing: 0.5,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.business_outlined, color: ConstColor.primaryColor, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: item.propertyName,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    if (item.unitName.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      CustomText(
                        title: item.unitName,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                    if (item.address.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      CustomText(
                        title: item.address,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLandlordCard(ContractorTenantDetailsController controller) {
    final item = controller.tenant.value;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: "LANDLORD INFORMATION",
            textSize: 11.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.bodyColor,
            letterSpacing: 0.5,
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: item.landlordName,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    if (item.landlordPhone.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      CustomText(
                        title: item.landlordPhone,
                        textSize: 12.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                    if (item.landlordEmail.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      CustomText(
                        title: item.landlordEmail,
                        textSize: 12.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ],
                ),
              ),
              if (item.landlordPhone.isNotEmpty)
                GestureDetector(
                  onTap: controller.onLandlordCallTap,
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: ConstColor.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.phone_outlined, color: ConstColor.primaryColor, size: 18.sp),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}