import 'package:flutter/material.dart';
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
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: "Last updated: 15 January 2025",
                    textSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    textColor: ConstColor.bodyColor,
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: ConstColor.dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSection("Agreement", "These Terms govern your use of the Landlord HQ application operated by Landlord HQ Ltd. By accessing the app, you accept these Terms in full."),
                        _buildSection("Account Registration", "You must provide accurate information when creating an account. You are responsible for maintaining the confidentiality of your login credentials.\n\nYou must be at least 18 years old and legally able to enter into binding contracts."),
                        _buildSection("Acceptable Use", "You agree not to misuse the platform, upload false information, harass other users, or attempt to gain unauthorized access to our systems.\n\nLandlord HQ is a management tool — you remain solely responsible for compliance with UK landlord-tenant law."),
                        _buildSection("Subscription & Payments", "Pro features require a paid subscription billed monthly or annually. Prices are shown before purchase and may change with 30 days notice.\n\nRefunds are handled per our refund policy. Cancel anytime via Subscription settings."),
                        _buildSection("Intellectual Property", "All content, trademarks, and software in Landlord HQ are owned by Landlord HQ Ltd. You may not copy, modify, or distribute without written permission."),
                        _buildSection("Limitation of Liability", "We are not liable for lost profits, data loss, or damages arising from your use of the platform. The app is provided 'as is' without warranties."),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection(String title, String body) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: title,
            textSize: 15.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 12.h),
          CustomText(
            title: body,
            textSize: 13.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.bodyColor,
            maxLine: 50,
          ),
        ],
      ),
    );
  }
}
