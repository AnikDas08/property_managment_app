import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../widget/CustomPasswordField/custom_password_field.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/change_password_controller.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChangePasswordController>(
      init: ChangePasswordController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Change Password",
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
                    CustomPasswordField(
                      fromTitle: "Current Password",
                      hintText: Text(
                        "Enter current password",
                        style: TextStyle(
                          color: ConstColor.bodyColor,
                          fontSize: 14.sp,
                        ),
                      ),
                      textController: controller.currentPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your current password';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.h),
                    CustomPasswordField(
                      fromTitle: "New Password",
                      hintText: Text(
                        "Enter new password",
                        style: TextStyle(
                          color: ConstColor.bodyColor,
                          fontSize: 14.sp,
                        ),
                      ),
                      textController: controller.newPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a new password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.h),
                    CustomPasswordField(
                      fromTitle: "Confirm Password",
                      hintText: Text(
                        "Confirm new password",
                        style: TextStyle(
                          color: ConstColor.bodyColor,
                          fontSize: 14.sp,
                        ),
                      ),
                      textController: controller.confirmPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your new password';
                        }
                        if (value != controller.newPasswordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 32.h),
                    CustomElevatedButton(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : controller.updatePassword,
                      color: ConstColor.primaryColor,
                      child: controller.isSubmitting.value
                          ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : CustomText(
                              title: 'Update Password',
                              textColor: Colors.white,
                              textSize: 16.sp,
                              fontWeight: FontWeight.w600,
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
