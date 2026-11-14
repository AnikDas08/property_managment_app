import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/tenant_drawer_controller.dart';

class TenantDrawer extends StatelessWidget {
  const TenantDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TenantDrawerController());
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Obx(
          () => Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Row(
                  children: [
                    ProfileAvatar(
                      url: controller.profile.value.avatarUrl,
                      name: controller.profile.value.name,
                      size: 52,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: controller.profile.value.name,
                            textSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                            maxLine: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          CustomText(
                            title: controller.profile.value.roleLabel,
                            textSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            textColor: ConstColor.bodyColor,
                            maxLine: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              _DrawerItem(
                icon: Icons.business_center_outlined, // Placeholder for hard hat
                title: "Contractors",
                onTap: () {
                  Navigator.pop(context); // Close Drawer
                  controller.onContractorsTap();
                },
              ),
              _DrawerItem(
                icon: Icons.phone_in_talk_outlined,
                title: ConstString.emergencyContact,
                onTap: () {
                  Navigator.pop(context); // Close Drawer
                  controller.onEmergencyContactTap();
                },
              ),
              _DrawerItem(
                icon: Icons.support_agent_outlined,
                title: "Help & FAQ",
                onTap: () {
                  Get.toNamed(AppRoutes.helpSupportScreen); // Close Drawer
                  // Logic will be handled by user
                },
              ),
              const Spacer(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    controller.onLogOutTap();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: ConstColor.errorColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, color: ConstColor.errorColor, size: 20.sp),
                        SizedBox(width: 8.w),
                        CustomText(
                          title: ConstString.logOut,
                          textSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.errorColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
      leading: Icon(icon, color: ConstColor.bodyColor, size: 22.sp),
      title: CustomText(
        title: title,
        textSize: 14.sp,
        fontWeight: FontWeight.w500,
        textColor: ConstColor.titleColor,
      ),
      onTap: onTap,
    );
  }
}
