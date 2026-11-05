import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/about_controller.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AboutController>(
      init: AboutController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "About",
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

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 80.w,
                      width: 80.w,
                      decoration: BoxDecoration(
                        color: ConstColor.primaryColor,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.business_rounded,
                          color: Colors.white,
                          size: 40.w,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    CustomText(
                      title: "Landlord HQ",
                      textSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      title: "Property management made simple",
                      textSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: ConstColor.dividerColor.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        title: "Version 1.0.0",
                        textSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.titleColor,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    if (controller.hasError.value)
                      TextButton(
                        onPressed: controller.fetchAbout,
                        child: CustomText(
                          title: 'Failed to load. Retry',
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                      )
                    else if (controller.content.value.isNotEmpty)
                      Html(
                        data: controller.content.value,
                        style: {
                          'body': Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            fontSize: FontSize(14.sp),
                            color: ConstColor.bodyColor,
                            textAlign: TextAlign.center,
                          ),
                        },
                      ),
                    SizedBox(height: 32.h),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: ConstColor.dividerColor),
                      ),
                      child: Column(
                        children: [
                          _buildContactRow(
                            icon: Icons.language_rounded,
                            title: "Website",
                            subtitle: "www.landlordhq.com",
                          ),
                          Divider(height: 1, color: ConstColor.dividerColor),
                          _buildContactRow(
                            icon: Icons.email_outlined,
                            title: "Email",
                            subtitle: "hello@landlordhq.com",
                          ),
                          Divider(height: 1, color: ConstColor.dividerColor),
                          _buildContactRow(
                            icon: Icons.location_on_outlined,
                            title: "Address",
                            subtitle: "42 Baker Street, London",
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40.h),
                    CustomText(
                      title: "© 2025 Landlord HQ Ltd. All rights reserved.",
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildContactRow({required IconData icon, required String title, required String subtitle}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          Icon(icon, color: ConstColor.bodyColor, size: 24.sp),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  title: title,
                  textSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                ),
                SizedBox(height: 2.h),
                CustomText(
                  title: subtitle,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  textColor: ConstColor.titleColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
