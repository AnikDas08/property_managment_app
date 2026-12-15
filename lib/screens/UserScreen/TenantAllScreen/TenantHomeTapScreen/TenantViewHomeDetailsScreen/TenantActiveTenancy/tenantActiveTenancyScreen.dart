import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantActiveTenancyController.dart';

class TenantActiveTenancyScreen extends GetView<TenantActiveTenancyController> {
  const TenantActiveTenancyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantActiveTenancyController>()) {
      Get.put(TenantActiveTenancyController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.activeTenancy,
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => await controller.fetchTenancyDetails(),
          child: Obx(
            () => controller.isLoading.value
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 200.h),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      //=========Property & Home Details Card=========//
                      _buildHomeDetailsCard(),
                      SizedBox(height: 16.h),

                      //=========Navigation ListTiles Card=========//
                      _buildNavigationListCard(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeDetailsCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //=========Header Row=========//
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: controller.propertyTitle.value,
                      textSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13.sp,
                          color: ConstColor.primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          title: controller.propertyLocation.value,
                          textSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(
                  path: controller.propertyImageUrl.value.isNotEmpty
                      ? controller.propertyImageUrl.value
                      : 'assets/images/home_screen_property.png',
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          SizedBox(height: 12.h),

          //=========Tenancy Sub-header Row=========//
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 14.sp,
                    color: ConstColor.primaryColor,
                  ),
                  SizedBox(width: 6.w),
                  CustomText(
                    title: ConstString.tenancyAndHomeDetailsUpper,
                    textSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.bodyColor,
                    letterSpacing: 0.5,
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: CustomText(
                  title: controller.leaseType.value,
                  textSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          //=========Table Header=========//
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: ConstString.itemUpper,
                textSize: 10.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.bodyColor,
              ),
              CustomText(
                title: ConstString.detailsUpper,
                textSize: 10.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.bodyColor,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          SizedBox(height: 10.h),

          //=========Item Rows=========//
          _buildItemRow(
            icon: Icons.king_bed_outlined,
            iconColor: ConstColor.primaryColor,
            iconBg: ConstColor.infoBg,
            label: ConstString.flatLayout,
            value: controller.flatLayoutDetail.value,
          ),
          _buildItemRow(
            icon: Icons.weekend_outlined,
            iconColor: ConstColor.purpleColor,
            iconBg: ConstColor.purpleBg,
            label: ConstString.furnishing,
            value: controller.furnishingDetail.value,
          ),
          _buildItemRow(
            icon: Icons.credit_card_outlined,
            iconColor: ConstColor.tenantIconColor,
            iconBg: ConstColor.tenantIconBg,
            label: ConstString.monthlyRent,
            value: controller.monthlyRentDetail.value,
          ),
          _buildItemRow(
            icon: Icons.calendar_today_outlined,
            iconColor: ConstColor.contractorIconColor,
            iconBg: ConstColor.contractorIconBg,
            label: ConstString.tenancyPeriod,
            value: controller.tenancyPeriodDetail.value,
          ),
          _buildItemRow(
            icon: Icons.shield_outlined,
            iconColor: const Color(0xFF0891B2),
            iconBg: const Color(0xFFCFFAFE),
            label: ConstString.tenancyDeposit,
            value: controller.tenancyDepositDetail.value,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 26.r,
                height: 26.r,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  icon,
                  size: 14.sp,
                  color: iconColor,
                ),
              ),
              SizedBox(width: 10.w),
              CustomText(
                title: label,
                textSize: 12.sp,
                fontWeight: FontWeight.w500,
                textColor: ConstColor.bodyColor,
              ),
            ],
          ),
          CustomText(
            title: value,
            textSize: 12.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationListCard() {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildNavItemTile(
            icon: Icons.assignment_outlined,
            iconColor: ConstColor.primaryColor,
            iconBg: ConstColor.infoBg,
            title: ConstString.houseRules,
            onTap: controller.onHouseRulesTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.description_outlined,
            iconColor: ConstColor.tenantIconColor,
            iconBg: ConstColor.tenantIconBg,
            title: ConstString.documents,
            onTap: controller.onDocumentsTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.shield_outlined,
            iconColor: ConstColor.primaryColor,
            iconBg: ConstColor.infoBg,
            title: ConstString.compliance,
            onTap: controller.onComplianceTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.delete_outline_rounded,
            iconColor: const Color(0xFF16A34A),
            iconBg: const Color(0xFFECFDF5),
            title: ConstString.binsLabel,
            onTap: controller.onBinsTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.inventory_2_outlined,
            iconColor: ConstColor.purpleColor,
            iconBg: ConstColor.purpleBg,
            title: ConstString.inventory,
            onTap: controller.onInventoryTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.notifications_active_outlined,
            iconColor: ConstColor.errorColor,
            iconBg: ConstColor.errorBg,
            title: ConstString.safetyAlarms,
            onTap: controller.onSafetyAlarmsTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.bolt_rounded,
            iconColor: ConstColor.contractorIconColor,
            iconBg: ConstColor.contractorIconBg,
            title: ConstString.servicesAndMetersLabel,
            onTap: controller.onServicesMetersTap,
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          _buildNavItemTile(
            icon: Icons.photo_library_outlined,
            iconColor: const Color(0xFF0891B2),
            iconBg: const Color(0xFFCFFAFE),
            title: ConstString.gallery,
            onTap: controller.onGalleryTap,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItemTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      leading: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          color: iconBg,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 19.sp,
        ),
      ),
      title: CustomText(
        title: title,
        textSize: 14.sp,
        fontWeight: FontWeight.w700,
        textColor: ConstColor.titleColor,
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 18.sp,
        color: ConstColor.bodyColor,
      ),
    );
  }
}
