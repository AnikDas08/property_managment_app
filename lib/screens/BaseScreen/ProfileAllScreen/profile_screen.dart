import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/const_color.dart';
import '../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../widget/text/custom_text.dart';
import 'Controller/profile_screen_controller.dart';
import 'Widget/profile_section_card.dart';
import 'Widget/profile_user_card.dart';

/// Single Profile tab shared by Landlord, Tenant and Contractor.
/// All role differences live in [ProfileScreenController] (driven by selectedUserRole).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileScreenController>(
      init: ProfileScreenController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(showBack: false, title: 'Profile'),
          body: SafeArea(
            child: RefreshIndicator(
              color: ConstColor.primaryColor,
              onRefresh: controller.fetchProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 12.h),
                    Obx(() {
                      return Column(
                        children: [
                          ProfileUserCard(
                            avatarUrl: controller.avatarUrl,
                            name: controller.userName,
                            subtitle: controller.userSubtitle,
                          ),
                          if (controller.isLoading.value) ...[
                            SizedBox(height: 8.h),
                            const LinearProgressIndicator(
                              color: ConstColor.primaryColor,
                              backgroundColor: ConstColor.infoBg,
                            ),
                          ],
                        ],
                      );
                    }),
                    SizedBox(height: 16.h),
                    ...controller.sections
                        .map((section) => ProfileSectionCard(section: section)),
                    CustomElevatedButton(
                      onPressed: controller.onLogOut,
                      isOutLined: true,
                      elevation: 0,
                      outLineColour: Colors.red,
                      child: CustomText(
                        title: 'Log out',
                        textColor: Colors.red,
                        textSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 20.h),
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
