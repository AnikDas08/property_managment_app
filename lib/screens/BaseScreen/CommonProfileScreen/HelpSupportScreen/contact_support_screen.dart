import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/contact_support_controller.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ContactSupportController>(
      init: ContactSupportController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: 'Contact Us',
            showBack: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomText(
                      title: 'Tell us about your issue and we will get back to you.',
                      textSize: 13.sp,
                      textColor: ConstColor.bodyColor,
                      maxLine: 3,
                    ),
                    SizedBox(height: 20.h),
                    CustomTextFormField(
                      fromTitle: 'Issue',
                      textController: controller.subjectController,
                      hintText: CustomText(
                        title: 'Enter your issue / subject',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an issue';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12.h),
                    CustomTextFormField(
                      fromTitle: 'Message',
                      textController: controller.messageController,
                      maxLine: 6,
                      minLines: 6,
                      hintText: CustomText(
                        title: 'Describe your issue in detail',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a message';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 28.h),
                    Obx(() {
                      final submitting = controller.isSubmitting.value;
                      return CustomElevatedButton(
                        onPressed: submitting ? null : controller.submitSupport,
                        color: ConstColor.primaryColor,
                        child: submitting
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : CustomText(
                                title: 'Contact Us',
                                textColor: Colors.white,
                                textSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                      );
                    }),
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
