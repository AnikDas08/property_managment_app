import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/contractorEmergencyContactController.dart';


class ContractorEmergencyContact extends StatelessWidget {
  const ContractorEmergencyContact({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ContractorEmergencyContactController>(
      init: ContractorEmergencyContactController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Emergency Contact",
            showBack: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: ConstColor.dividerColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52.r,
                      height: 52.r,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/home_screen_property.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: controller.landlordName,
                            textSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 4.h),
                          CustomText(
                            title: controller.landlordPhone,
                            textSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                    ),
                    CustomElevatedButton(
                      onPressed: controller.onCallTap,
                      width: 80,
                      height: 36,
                      isOutLined: true,
                      outLineColour: ConstColor.primaryColor,
                      borderColor: ConstColor.dividerColor,
                      buttonBorderRadius: 20,
                      horizontal: 0,
                      vertical: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone_outlined, color: ConstColor.primaryColor, size: 16.sp),
                          SizedBox(width: 6.w),
                          CustomText(
                            title: "Call",
                            textSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
