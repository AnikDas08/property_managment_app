import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantMainHomeController.dart';

class TenantMainHomeScreen extends GetView<TenantMainHomeController> {
  const TenantMainHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantMainHomeController>()) {
      Get.put(TenantMainHomeController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      drawer: _buildTenantDrawer(context),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              //=========Header Row=========//
              _buildTopHeaderRow(context),
              SizedBox(height: 16.h),

              //=========Active Tenancy Gradient Card=========//
              _buildActiveTenancyCard(),
              SizedBox(height: 16.h),

              //=========Next Rent Due Card=========//
              _buildNextRentDueCard(),
              SizedBox(height: 20.h),

              //=========Pending Charges Section=========//
              CustomText(
                title: ConstString.pendingCharges,
                textSize: 16.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 10.h),
              _buildPendingChargeCard(),
              SizedBox(height: 20.h),

              //=========Quick Actions Section=========//
              CustomText(
                title: ConstString.quickActions,
                textSize: 16.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 10.h),
              _buildQuickActionsCard(),
              SizedBox(height: 16.h),

              //=========Building Announcement Banner=========//
              _buildBuildingAnnouncementBanner(),
            ],
          ),
        ),
      ),
    );
  }

  //=========Top Header Row=========//
  Widget _buildTopHeaderRow(BuildContext context) {
    return Row(
      children: [
        Builder(
          builder: (scaffoldContext) => IconButton(
            icon: Icon(
              Icons.menu_rounded,
              color: ConstColor.titleColor,
              size: 24.sp,
            ),
            onPressed: () => controller.onOpenDrawer(scaffoldContext),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: const AppImage(
            path: 'assets/images/home_screen_property.png',
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                title: ConstString.goodEvening,
                textSize: 12.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
              CustomText(
                title: controller.tenantName.value,
                textSize: 16.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
            ],
          ),
        ),
        AppBarBell(
          onTap: controller.onNotificationTap,
          badgeCount: 0,
        ),
      ],
    );
  }

  //=========Active Tenancy Gradient Card=========//
  Widget _buildActiveTenancyCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0438C9),
            Color(0xFF2563EB),
            Color(0xFF3B82F6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withAlpha(60),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10.w,
            bottom: -10.h,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset(
                'assets/images/home_screen_property.png',
                width: 120.w,
                height: 100.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                title: ConstString.activeTenancyUpper,
                textSize: 11.sp,
                fontWeight: FontWeight.w600,
                textColor: Colors.white.withAlpha(200),
                letterSpacing: 0.8,
              ),
              SizedBox(height: 6.h),
              CustomText(
                title: controller.activeFlat.value,
                textSize: 22.sp,
                fontWeight: FontWeight.w800,
                textColor: Colors.white,
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Icon(
                    Icons.home_outlined,
                    size: 15.sp,
                    color: Colors.white.withAlpha(230),
                  ),
                  SizedBox(width: 4.w),
                  CustomText(
                    title: controller.propertyAddress.value,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    textColor: Colors.white.withAlpha(230),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: controller.onViewHomeDetails,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(45),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.white.withAlpha(80),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: ConstString.viewHomeDetails,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  //=========Next Rent Due Card=========//
  Widget _buildNextRentDueCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: ConstString.nextRentDue,
                textSize: 13.sp,
                fontWeight: FontWeight.w500,
                textColor: ConstColor.bodyColor,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 13.sp,
                      color: const Color(0xFFD97706),
                    ),
                    SizedBox(width: 4.w),
                    CustomText(
                      title: ConstString.paymentDue,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      textColor: const Color(0xFFD97706),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: controller.rentAmount.value,
                      textSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13.sp,
                          color: ConstColor.bodyColor,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          title: controller.rentDueDate.value,
                          textSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      title: controller.lastPaidInfo.value,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
              CustomElevatedButton(
                height: 44,
                width: 100,
                color: ConstColor.primaryColor,
                buttonBorderRadius: 12,
                horizontal: 0,
                vertical: 0,
                onPressed: controller.onPayRent,
                child: CustomText(
                  title: ConstString.payRent,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  //=========Pending Charge Card=========//
  Widget _buildPendingChargeCard() {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.build_rounded,
              size: 20.sp,
              color: ConstColor.primaryColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  title: controller.pendingChargeTitle.value,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                  maxLine: 1,
                ),
                SizedBox(height: 2.h),
                CustomText(
                  title: controller.pendingChargeDueDate.value,
                  textSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          CustomText(
            title: controller.pendingChargeAmount.value,
            textSize: 15.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(width: 10.w),
          CustomElevatedButton(
            height: 34,
            width: 54,
            color: const Color(0xFFEFF6FF),
            buttonBorderRadius: 10,
            horizontal: 0,
            vertical: 0,
            onPressed: controller.onPayPendingCharge,
            child: CustomText(
              title: ConstString.pay,
              textSize: 12.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  //=========Quick Actions Card=========//
  Widget _buildQuickActionsCard() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _QuickActionItem(
            icon: Icons.description_outlined,
            iconBg: const Color(0xFFEFF6FF),
            iconColor: ConstColor.primaryColor,
            label: ConstString.reportIssue,
            onTap: controller.onReportIssue,
          ),
          _QuickActionItem(
            icon: Icons.chat_bubble_outline_rounded,
            iconBg: const Color(0xFFDCFCE7),
            iconColor: const Color(0xFF16A34A),
            label: ConstString.messageLandlord,
            onTap: controller.onMessageLandlord,
          ),
          _QuickActionItem(
            icon: Icons.credit_card_outlined,
            iconBg: const Color(0xFFEDE9FE),
            iconColor: ConstColor.purpleColor,
            label: ConstString.payments,
            onTap: controller.onPayments,
          ),
          _QuickActionItem(
            icon: Icons.campaign_outlined,
            iconBg: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            label: ConstString.announcements,
            badgeCount: controller.unreadAnnouncements.value,
            onTap: controller.onAnnouncements,
          ),
        ],
      ),
    );
  }

  //=========Building Announcement Banner=========//
  Widget _buildBuildingAnnouncementBanner() {
    return GestureDetector(
      onTap: controller.onBuildingAnnouncementTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFDCFCE7)),
        ),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.campaign_rounded,
                size: 20.sp,
                color: const Color(0xFF16A34A),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: ConstString.buildingAnnouncementUpper,
                    textSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    textColor: const Color(0xFF16A34A),
                    letterSpacing: 0.5,
                  ),
                  SizedBox(height: 2.h),
                  CustomText(
                    title: controller.buildingAnnouncementTeaser.value,
                    textSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    textColor: ConstColor.titleColor,
                    maxLine: 2,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: ConstColor.bodyColor,
            ),
          ],
        ),
      ),
    );
  }

  //=========Tenant Drawer Structure=========//
  Widget _buildTenantDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: ConstColor.primaryColor,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: const AppImage(
                  path: 'assets/images/home_screen_property.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            accountName: CustomText(
              title: controller.tenantName.value,
              textSize: 16.sp,
              fontWeight: FontWeight.w700,
              textColor: Colors.white,
            ),
            accountEmail: CustomText(
              title: ConstString.tenantRole,
              textSize: 12.sp,
              fontWeight: FontWeight.w400,
              textColor: Colors.white.withAlpha(200),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.phone_in_talk_rounded,
              color: ConstColor.primaryColor,
              size: 22.sp,
            ),
            title: CustomText(
              title: ConstString.emergencyContact,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.titleColor,
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const Divider(color: ConstColor.dividerColor),
          const Spacer(),
          ListTile(
            leading: Icon(
              Icons.logout_rounded,
              color: ConstColor.errorColor,
              size: 22.sp,
            ),
            title: CustomText(
              title: ConstString.logOut,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.errorColor,
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    this.badgeCount = 0,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22.sp,
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -4.r,
                  right: -4.r,
                  child: Container(
                    width: 18.r,
                    height: 18.r,
                    decoration: const BoxDecoration(
                      color: ConstColor.errorColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: CustomText(
                        title: '$badgeCount',
                        textSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        textColor: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.h),
          SizedBox(
            width: 72.w,
            child: CustomText(
              title: label,
              textSize: 11.sp,
              fontWeight: FontWeight.w500,
              textColor: ConstColor.titleColor,
              textAlign: TextAlign.center,
              maxLine: 2,
            ),
          ),
        ],
      ),
    );
  }
}
