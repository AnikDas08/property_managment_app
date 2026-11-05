import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/terms_conditions_controller.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TermsConditionsController>(
      init: TermsConditionsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Terms & Conditions",
            showBack: true,
          ),
          body: SafeArea(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                );
              }

              if (controller.hasError.value) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: 'Failed to load terms & conditions',
                        textSize: 14.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                      SizedBox(height: 12.h),
                      TextButton(
                        onPressed: controller.fetchTerms,
                        child: CustomText(
                          title: 'Retry',
                          textSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.content.value.isEmpty) {
                return Center(
                  child: CustomText(
                    title: 'No terms & conditions available',
                    textSize: 14.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                );
              }

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Html(
                    data: controller.content.value,
                    style: {
                      'body': Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(13.sp),
                        color: ConstColor.bodyColor,
                      ),
                    },
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
