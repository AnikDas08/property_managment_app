import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/privacy_policy_controller.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PrivacyPolicyController>(
      init: PrivacyPolicyController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Privacy Policy",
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
                        _buildSection("Introduction", "Landlord HQ Ltd (\"we\", \"us\") respects your privacy. This policy explains how we collect, use, and protect your personal data when you use the Landlord HQ mobile application and related services.\n\nBy using Landlord HQ, you agree to the collection and use of information in accordance with this policy."),
                        _buildSection("Information We Collect", "We collect information you provide directly: name, email, phone number, property addresses, tenant details, and payment information.\n\nWe automatically collect device information, usage analytics, and log data to improve our services."),
                        _buildSection("How We Use Your Data", "To provide and maintain the property management platform.\n\nTo send rent reminders, maintenance notifications, and compliance alerts.\n\nTo process payments and generate financial reports.\n\nTo improve our app and develop new features."),
                        _buildSection("Data Sharing", "We do not sell your personal data. We may share data with service providers (payment processors, cloud hosting) under strict confidentiality agreements.\n\nWe may disclose data if required by law or to protect our rights."),
                        _buildSection("Data Security", "We implement security measures to protect your personal information, but please remember that no method of transmission over the internet or electronic storage is 100% secure."),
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
