// lib/screens/UserScreen/LandlordAllScreen/Drawer/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_icons.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/app_drawer_controller.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AppDrawerController());
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Obx(
              () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    ProfileAvatar(
                      url: controller.profile.value.avatarUrl,
                      name: controller.profile.value.name,
                      size: 48,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: controller.profile.value.name,
                            textSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                            maxLine: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          CustomText(
                            title: controller.profile.value.roleLabel,
                            textSize: 12.sp,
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
              Divider(color: ConstColor.dividerColor, height: 1),
              SizedBox(height: 8.h),
              _DrawerItem(svgPath: ConstIcons.notificationIcon, label: ConstString.smartReminders, onTap: controller.openSmartReminders),
              _DrawerItem(svgPath: ConstIcons.peopleIconDrawer, label: ConstString.tenants, onTap: controller.openTenants),
              _DrawerItem(svgPath: ConstIcons.contractorsIcon, label: ConstString.contractors, onTap: controller.openContractors),
              _DrawerItem(svgPath: ConstIcons.helpAndFaqIcon, label: ConstString.helpAndFaq, onTap: controller.openHelpFaq),
              const Spacer(),
              Padding(
                padding: EdgeInsets.all(16.r),
                child: GestureDetector(
                  onTap: controller.logout,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    decoration: BoxDecoration(color: ConstColor.errorBg, borderRadius: BorderRadius.circular(12.r)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, size: 16.sp, color: ConstColor.errorColor),
                        SizedBox(width: 6.w),
                        CustomText(title: ConstString.logOut, textSize: 13.sp, fontWeight: FontWeight.w600, textColor: ConstColor.errorColor),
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
  const _DrawerItem({
    this.icon,
    this.svgPath,
    required this.label,
    required this.onTap,
  }) : assert(icon != null || svgPath != null, 'Provide either icon or svgPath');

  final IconData? icon;
  final String? svgPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: svgPath != null
          ? SvgPicture.asset(
        svgPath!,
        width: 20.sp,
        height: 20.sp,
        colorFilter: ColorFilter.mode(
          ConstColor.titleColor,
          BlendMode.srcIn,
        ),
      )
          : Icon(icon, size: 20.sp, color: ConstColor.titleColor),
      title: CustomText(
        title: label,
        textSize: 14.sp,
        fontWeight: FontWeight.w500,
        textColor: ConstColor.titleColor,
      ),
      onTap: onTap,
    );
  }
}