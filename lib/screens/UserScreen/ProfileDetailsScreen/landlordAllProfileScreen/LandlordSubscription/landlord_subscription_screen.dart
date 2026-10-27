import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/landlord_subscription_controller.dart';

class LandlordSubscriptionScreen extends StatelessWidget {
  const LandlordSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LandlordSubscriptionController>(
      init: LandlordSubscriptionController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Subscription",
            showBack: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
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
                          title: "CURRENT PLAN",
                          textSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.primaryColor,
                        ),
                        SizedBox(height: 8.h),
                        CustomText(
                          title: "Pro Landlord",
                          textSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                        ),
                        SizedBox(height: 8.h),
                        CustomText(
                          title: "£19/month · Renews Mar 15, 2025",
                          textSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: ConstColor.dividerColor),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.features.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: ConstColor.dividerColor,
                      ),
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_rounded,
                                color: ConstColor.tenantIconColor,
                                size: 20.sp,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: CustomText(
                                  title: controller.features[index],
                                  textSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                  textColor: ConstColor.titleColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 24.h),
                  CustomElevatedButton(
                    onPressed: controller.managePlan,
                    color: ConstColor.primaryColor,
                    child: CustomText(
                      title: "Manage Plan",
                      textColor: Colors.white,
                      textSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
