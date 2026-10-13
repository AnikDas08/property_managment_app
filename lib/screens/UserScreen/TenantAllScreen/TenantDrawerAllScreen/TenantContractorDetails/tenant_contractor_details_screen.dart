import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/tenant_contractor_details_controller.dart';

class TenantContractorDetailsScreen extends StatelessWidget {
  const TenantContractorDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TenantContractorDetailsController>(
      init: TenantContractorDetailsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Contractor",
            showBack: true,
          ),
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              children: [
                _buildProfileCard(controller),
                SizedBox(height: 16.h),
                _buildContactDetailsCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(TenantContractorDetailsController controller) {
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
              Stack(
                children: [
                  Container(
                    width: 56.r,
                    height: 56.r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/home_screen_property.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 14.r,
                      height: 14.r,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomText(
                          title: controller.contractor.name,
                          textSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.verified, color: ConstColor.primaryColor, size: 16.sp),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        CustomStatusChip(
                          label: controller.contractor.role,
                          color: ConstColor.contractorIconColor,
                          backgroundColor: ConstColor.contractorIconBg,
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.star, color: const Color(0xFFD97706), size: 12.sp),
                              SizedBox(width: 4.w),
                              CustomText(
                                title: controller.contractor.rating,
                                textSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                textColor: const Color(0xFFD97706),
                              ),
                            ],
                          ),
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
                child: CustomElevatedButton(
                  onPressed: controller.onCallTap,
                  isOutLined: true,
                  outLineColour: ConstColor.primaryColor,
                  borderColor: ConstColor.dividerColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.phone_outlined, color: ConstColor.primaryColor, size: 16.sp),
                      SizedBox(width: 8.w),
                      CustomText(
                        title: "Call",
                        textSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                    ],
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

  Widget _buildContactDetailsCard() {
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
          Row(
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
                title: "+44 7700 900203",
                textSize: 13.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.titleColor,
              ),
            ],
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
              CustomText(
                title: "bookings@electricfx.co.uk",
                textSize: 13.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.titleColor,
              ),
            ],
          ),
          SizedBox(height: 24.h),
          CustomText(
            title: "Tap to copy details · Use phone or email to reach directly",
            textSize: 11.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.bodyColor,
          ),
        ],
      ),
    );
  }
}
