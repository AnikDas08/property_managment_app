// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/property_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../models/property_model.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../widget/CustomSegmentedToggle/custom_segmented_toggle.dart';
import '../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import '../Properties/controller/properties_controller.dart';
import '../Properties/model/properties_filter.dart';
import '../../DrawerAllScreen/SmartReminders/controller/smart_reminders_controller.dart';
import 'Records/controller/records_controller.dart';
import 'Records/model/records_model.dart';
import 'controller/property_detail_controller.dart';
import 'model/property_detail_model.dart';
import '../../../../../widget/DetailRow/detail_row.dart';
import 'widget/nav_list_tile.dart';

class PropertyDetailScreen extends GetView<PropertyDetailController> {
  const PropertyDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final property = controller.property.value;
      if (property == null) return const Scaffold(body: SizedBox.shrink());

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: property.name,
          // Top "Add unit" removed — the "Add" button beside "Flats & Units" does the same.
        ),
        body: Column(
          children: [
            _PropertyDetailTabBar(
              selectedIndex: controller.selectedTabIndex.value,
              onChanged: controller.selectTab,
            ),
            Expanded(
              child: switch (controller.selectedTabIndex.value) {
                0 => _OverviewTab(property: property),
                1 => const _TenantsTab(),
                2 => _InfoTab(property: property),
                _ => const _RecordsTab(),
              },
            ),
          ],
        ),
      );
    });
  }
}

class _PropertyDetailTabBar extends StatelessWidget {
  const _PropertyDetailTabBar({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static final _tabs = [
    (icon: Icons.grid_view_rounded, label: ConstString.overview),
    (icon: Icons.people_outline_rounded, label: ConstString.tenants),
    (icon: Icons.apartment_rounded, label: ConstString.info),
    (icon: Icons.folder_outlined, label: ConstString.records),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isSelected = index == selectedIndex;
          final tab = _tabs[index];
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? ConstColor.primaryColor
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      tab.icon,
                      size: 18.sp,
                      color: isSelected
                          ? ConstColor.primaryColor
                          : ConstColor.bodyColor,
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      title: tab.label,
                      textSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      textColor: isSelected
                          ? ConstColor.primaryColor
                          : ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.property});

  final PropertyModel property;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PropertyDetailController>();
    return Obx(
      () => ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          _PropertyDetailHeaderCard(property: property, controller: controller),
          SizedBox(height: 16.h),
          CustomSegmentedToggle(
            options: [
              SegmentedOption(label: ConstString.all),
              SegmentedOption(label: ConstString.occupied),
              SegmentedOption(label: ConstString.vacant),
            ],
            selectedIndex: PropertiesFilter.values.indexOf(
              controller.unitFilter.value,
            ),
            onChanged: (i) =>
                controller.selectUnitFilter(PropertiesFilter.values[i]),
          ),
          SizedBox(height: 14.h),
          Row(
            // "Flats & Units" title removed — only the Add button, on the right.
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: controller.openAddUnit,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16.sp, color: ConstColor.primaryColor),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: 'Add',
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (controller.filteredFlats.isEmpty)
            Container(
              padding: EdgeInsets.symmetric(vertical: 36.h),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    Icons.apartment_outlined,
                    size: 40.sp,
                    color: ConstColor.bodyColor.withAlpha(120),
                  ),
                  SizedBox(height: 8.h),
                  CustomText(
                    title: 'No flats available',
                    textSize: 13.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
            )
          else
            ...controller.filteredFlats.map(
              (flat) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _FlatCard(unit: flat),
              ),
            ),
        ],
      ),
    );
  }
}

class _PropertyDetailHeaderCard extends StatelessWidget {
  const _PropertyDetailHeaderCard({
    required this.property,
    required this.controller,
  });

  final PropertyModel property;
  final PropertyDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        children: [
          // Shown only for HMO properties.
          if (property.isHmo) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: CustomStatusChip(
                label: ConstString.hmoProperty,
                icon: Icons.meeting_room_outlined,
                color: ConstColor.primaryColor,
                backgroundColor: ConstColor.primaryColor.withAlpha(20),
              ),
            ),
            SizedBox(height: 10.h),
          ],
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: property.photoUrls.isNotEmpty
                    ? GestureDetector(
                        onTap: () => FullScreenImageViewer.show(
                          property.photoUrls.first,
                          title: ConstString.propertyPhotos,
                          gallery: property.photoUrls,
                        ),
                        child: AppImage(
                          url: (property.photoUrls.first.startsWith('http') || property.photoUrls.first.startsWith('/'))
                              ? property.photoUrls.first
                              : null,
                          filePath: (!property.photoUrls.first.startsWith('http') && !property.photoUrls.first.startsWith('/'))
                              ? property.photoUrls.first
                              : null,
                          width: 66.r,
                          height: 66.r,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        width: 66.r,
                        height: 66.r,
                        color: ConstColor.dividerColor,
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 30.sp,
                          color: ConstColor.bodyColor.withAlpha(120),
                        ),
                      ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HeaderStat(
                      icon: Icons.door_front_door_outlined,
                      value: '${controller.totalUnits}',
                      label: ConstString.units,
                    ),
                    _HeaderStat(
                      icon: Icons.people_outline_rounded,
                      value: '${controller.occupiedUnits}',
                      label: ConstString.occupied,
                    ),
                    _HeaderStat(
                      icon: Icons.door_back_door_outlined,
                      value: '${controller.vacantUnits}',
                      label: ConstString.vacant,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: ConstColor.dividerColor, height: 1),
          SizedBox(height: 10.h),
          Row(
            children: [
              CustomText(
                title: ConstString.totalRent,
                textSize: 11.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.bodyColor,
                letterSpacing: 0.4,
              ),
              const Spacer(),
              Icon(
                Icons.receipt_long_outlined,
                size: 14.sp,
                color: ConstColor.primaryColor,
              ),
              SizedBox(width: 4.w),
              CustomText(
                title: controller.formattedTotalRent,
                textSize: 14.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18.sp, color: ConstColor.titleColor),
            SizedBox(width: 3.w),
            CustomText(
              title: value,
              textSize: 18.sp,
              fontWeight: FontWeight.w800,
              textColor: ConstColor.titleColor,
            ),
          ],
        ),
        SizedBox(height: 2.h),
        CustomText(
          title: label,
          textSize: 10.sp,
          textColor: ConstColor.titleColor.withAlpha(160),
        ),
      ],
    );
  }
}

class _FlatCard extends StatelessWidget {
  const _FlatCard({required this.unit});

  final UnitDetailModel unit;

  @override
  Widget build(BuildContext context) {
    final photo = unit.photoUrl;
    final isNetwork =
        photo != null && (photo.startsWith('http') || photo.startsWith('/'));

    return GestureDetector(
      onTap: () => Get.find<PropertyDetailController>().openUnitDetail(unit),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: photo != null && photo.isNotEmpty
                  ? AppImage(
                      url: isNetwork ? photo : null,
                      filePath: isNetwork ? null : photo,
                      width: 52.r,
                      height: 52.r,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 52.r,
                      height: 52.r,
                      color: ConstColor.screenBackground,
                      child: Icon(
                        Icons.apartment_rounded,
                        size: 26.sp,
                        color: ConstColor.bodyColor.withAlpha(120),
                      ),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: unit.label,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 2.h),
                  CustomText(
                    title: unit.bedBathLabel.isNotEmpty
                        ? unit.bedBathLabel
                        : (unit.floorLabel.isNotEmpty
                            ? unit.floorLabel
                            : 'Flat'),
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomStatusChip(
                  label: unit.isOccupied
                      ? ConstString.occupied
                      : ConstString.vacant,
                  color: unit.isOccupied
                      ? ConstColor.tenantIconColor
                      : ConstColor.contractorIconColor,
                  backgroundColor: unit.isOccupied
                      ? ConstColor.tenantIconBg
                      : ConstColor.contractorIconBg,
                ),
                SizedBox(height: 4.h),
                CustomText(
                  title: unit.formattedRent != null &&
                          unit.formattedRent!.isNotEmpty
                      ? unit.formattedRent!
                      : '£${unit.rent.toStringAsFixed(0)}/mo',
                  textSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
              ],
            ),
            SizedBox(width: 4.w),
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
}

class _TenantsTab extends StatelessWidget {
  const _TenantsTab();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PropertyDetailController>();
    return SafeArea(
      child: Obx(
        () {
          final tenants = controller.tenants;
          return ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              CustomText(
                title: '${tenants.length} ${ConstString.activeLower}',
                textSize: 12.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.bodyColor,
              ),
              SizedBox(height: 10.h),
              if (tenants.isEmpty)
                Container(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline_rounded,
                        size: 40.sp,
                        color: ConstColor.bodyColor.withAlpha(120),
                      ),
                      SizedBox(height: 8.h),
                      CustomText(
                        title: 'No tenants found',
                        textSize: 13.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                )
              else
                ...tenants.map(
                  (t) => Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: _TenantListTile(
                      data: t,
                      onTap: () => controller.openTenantDetails(t),
                    ),
                  ),
                ),
              SizedBox(height: tenants.isEmpty ? 16.h : 6.h),
              CustomElevatedButton(
                onPressed: controller.openInviteTenant,
                icon: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                child: CustomText(
                  title: ConstString.inviteTenant,
                  textColor: Colors.white,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TenantListTile extends StatelessWidget {
  const _TenantListTile({required this.data, required this.onTap});

  final PropertyTenantModel data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: Row(
          children: [
            ProfileAvatar(
              url: data.avatarUrl,
              name: data.name,
              size: 40,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: data.name,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 2.h),
                  CustomText(
                    title: data.formattedRent != null &&
                            data.formattedRent!.isNotEmpty
                        ? (data.unitLabel.isNotEmpty
                            ? '${data.unitLabel} · ${data.formattedRent}'
                            : data.formattedRent!)
                        : (data.unitLabel.isNotEmpty
                            ? '${data.unitLabel} · £${data.rent.toStringAsFixed(0)}/mo'
                            : '£${data.rent.toStringAsFixed(0)}/mo'),
                    textSize: 12.sp,
                    textColor: ConstColor.bodyColor,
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
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({required this.property});

  final PropertyModel property;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PropertyDetailController>();
    return SafeArea(
      child: Obx(() {
        final p = controller.property.value ?? property;
        return ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: ConstColor.dividerColor),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _HeaderStat(
                        icon: Icons.door_front_door_outlined,
                        value: '${controller.totalUnits}',
                        label: ConstString.units,
                      ),
                    ),
                    VerticalDivider(
                      color: ConstColor.dividerColor,
                      thickness: 1.w,
                      indent: 2.h,
                      endIndent: 2.h,
                    ),
                    Expanded(
                      child: _HeaderStat(
                        icon: Icons.people_outline_rounded,
                        value: '${controller.occupiedUnits}',
                        label: ConstString.occupied,
                      ),
                    ),
                    VerticalDivider(
                      color: ConstColor.dividerColor,
                      thickness: 1.w,
                      indent: 2.h,
                      endIndent: 2.h,
                    ),
                    Expanded(
                      child: _HeaderStat(
                        icon: Icons.door_back_door_outlined,
                        value: '${controller.vacantUnits}',
                        label: ConstString.vacant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: ConstString.propertyPhotos,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    GestureDetector(
                      onTap: controller.openPropertyPhotos,
                      child: CustomText(
                        title: ConstString.viewAllLabel,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  height: 70.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: p.photoUrls.length,
                    separatorBuilder: (_, index) => SizedBox(width: 8.w),
                    itemBuilder: (context, index) {
                      final photo = p.photoUrls[index];
                      final isNetwork = photo.startsWith('http') || photo.startsWith('/');
                      return GestureDetector(
                        onTap: () => FullScreenImageViewer.show(
                          photo,
                          title: ConstString.propertyPhotos,
                          gallery: p.photoUrls,
                          initialIndex: index,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: AppImage(
                            url: isNetwork ? photo : null,
                            filePath: isNetwork ? null : photo,
                            width: 100.w,
                            height: 111.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: CustomText(
                  title: ConstString.propertyInformation,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
              ),
              GestureDetector(
                onTap: controller.openEditPropertyInfo,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 14.sp,
                        color: ConstColor.primaryColor,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: ConstString.editPropertyAction,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: ConstColor.titleColor.withAlpha(30))
            ),
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.location_on_outlined,
                  label: ConstString.address,
                  value: p.address ?? '-',
                ),
                DetailRow(
                  icon: Icons.markunread_mailbox_outlined,
                  label: ConstString.postcode,
                  value: p.postcode ?? '-',
                ),
                DetailRow(
                  icon: Icons.home_work_outlined,
                  label: ConstString.type,
                  value: p.propertyType?.label ?? '-',
                ),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: ConstString.yearBuilt,
                  value: p.yearBuilt ?? '-',
                ),
                DetailRow(
                  icon: Icons.event_outlined,
                  label: ConstString.datePurchased,
                  value: p.datePurchased != null
                      ? PropertiesController.formatDate(p.datePurchased!)
                      : '-',
                ),
                DetailRow(
                  icon: Icons.trending_up_rounded,
                  label: ConstString.valuation,
                  value: p.valuation != null
                      ? '£${p.valuation!.toStringAsFixed(0)}'
                      : '-',
                ),
                DetailRow(
                  icon: Icons.calendar_month_outlined,
                  label: ConstString.valuationDate,
                  value: p.valuationDate != null
                      ? PropertiesController.formatDate(p.valuationDate!)
                      : '-',
                ),
                // Hidden: not editable on Edit Property form.
                // DetailRow(
                //   icon: Icons.straighten_outlined,
                //   label: ConstString.totalSizeSqft,
                //   value: p.totalSizeSqft ?? '-',
                // ),
                DetailRow(
                  icon: Icons.bolt_outlined,
                  label: ConstString.epcRatingLabel,
                  value: p.epcRating != null
                      ? 'Rating ${p.epcRating!.label}'
                      : '-',
                ),
                DetailRow(
                  icon: Icons.event_available_outlined,
                  label: ConstString.epcExpiry,
                  value: p.epcExpiry != null
                      ? PropertiesController.formatDate(p.epcExpiry!)
                      : '-',
                ),
                DetailRow(
                  icon: Icons.verified_user_outlined,
                  label: ConstString.insuranceRenewal,
                  value: p.insuranceRenewal != null
                      ? PropertiesController.formatDate(p.insuranceRenewal!)
                      : '-',
                ),
                DetailRow(
                  icon: Icons.account_balance_outlined,
                  label: ConstString.councilTax,
                  value: p.councilTaxBand?.label ?? '-',
                  isLast: true,
                ),
              ],
            ),
          ),
          if (p.notes != null) ...[
            SizedBox(height: 16.h),
            CustomText(
              title: ConstString.notesUpper,
              textSize: 11.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.bodyColor,
              letterSpacing: 0.5,
            ),
            SizedBox(height: 6.h),
            CustomText(
              title: p.notes!,
              textSize: 13.sp,
              textColor: ConstColor.titleColor,
              textHeight: 1.4,
              maxLine: 10,
            ),
          ],
          SizedBox(height: 16.h),
          NavListTile(
            icon: Icons.dashboard_outlined,
            iconColor: ConstColor.tenantIconColor,
            iconBg: ConstColor.tenantIconBg,
            title: ConstString.floorPlansAndLayouts,
            subtitle:
                '${p.floorPlanUrls.length} ${ConstString.layoutsUploadedSuffix}',
            onTap: controller.openFloorPlans,
          ),
          SizedBox(height: 8.h),
          NavListTile(
            icon: Icons.bolt_outlined,
            iconColor: ConstColor.primaryColor,
            iconBg: ConstColor.infoBg,
            title: ConstString.buildingCommunalServices,
            subtitle: 'Main Stopcock, Bin collection, Common power & bays',
            onTap: controller.openServicesMeters,
          ),
        ],
      );
    }));
  }
}

class _RecordsTab extends StatelessWidget {
  const _RecordsTab();

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RecordsController(), tag: 'records');
    if (Get.isRegistered<PropertyDetailController>()) {
      final prop = Get.find<PropertyDetailController>().property.value;
      if (prop != null) {
        controller.propertyId = prop.id;
        controller.loadComplianceFromProperty(prop);
      }
    }
    final categories = [
      RecordCategoryModel(
        id: 'compliance',
        icon: Icons.shield_outlined,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
        title: ConstString.compliance,
        subtitle: ConstString.complianceSubtitle,
      ),
      RecordCategoryModel(
        id: 'safety',
        icon: Icons.notifications_active_outlined,
        iconColor: ConstColor.contractorIconColor,
        iconBg: ConstColor.contractorIconBg,
        title: ConstString.safetyAlarms,
        subtitle: ConstString.safetyAlarmsSubtitle,
      ),
      RecordCategoryModel(
        id: 'appliances',
        icon: Icons.local_fire_department_outlined,
        iconColor: ConstColor.errorColor,
        iconBg: ConstColor.errorBg,
        title: ConstString.appliances,
        subtitle: ConstString.appliancesSubtitle,
      ),
      RecordCategoryModel(
        id: 'inspections',
        icon: Icons.fact_check_outlined,
        iconColor: ConstColor.tenantIconColor,
        iconBg: ConstColor.tenantIconBg,
        title: ConstString.inspections,
        subtitle: ConstString.inspectionsSubtitle,
      ),
      RecordCategoryModel(
        id: 'inventories',
        icon: Icons.inventory_2_outlined,
        iconColor: ConstColor.purpleColor,
        iconBg: ConstColor.purpleBg,
        title: ConstString.inventories,
        subtitle: ConstString.inventoriesSubtitle,
      ),
      RecordCategoryModel(
        id: 'house_rules',
        icon: Icons.menu_book_outlined,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
        title: ConstString.houseRules,
        subtitle: ConstString.houseRulesSubtitle,
      ),
      RecordCategoryModel(
        id: 'vault',
        icon: Icons.folder_shared_outlined,
        iconColor: ConstColor.contractorIconColor,
        iconBg: ConstColor.contractorIconBg,
        title: ConstString.documentVault,
        subtitle: ConstString.documentVaultSubtitle,
      ),
      RecordCategoryModel(
        id: 'smart_reminders',
        icon: Icons.alarm_on_outlined,
        iconColor: ConstColor.tenantIconColor,
        iconBg: ConstColor.tenantIconBg,
        title: ConstString.smartReminders,
        subtitle: ConstString.smartRemindersSubtitle,
      ),
      RecordCategoryModel(
        id: 'bins',
        icon: Icons.delete_outline_rounded,
        iconColor: ConstColor.primaryColor,
        iconBg: ConstColor.infoBg,
        title: 'Bins Collection',
        subtitle: 'Blue, Brown, Grey & Green',
      ),
    ];

    return SafeArea(
      child: GridView.builder(
        padding: EdgeInsets.all(16.r),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 1.45,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final c = categories[index];
          return GestureDetector(
            onTap: () {
              switch (c.id) {
                case 'compliance':
                  controller.openComplianceHub();
                  break;
                case 'safety':
                  Get.toNamed(AppRoutes.safetyAlarmsScreen);
                  break;
                case 'appliances':
                  Get.toNamed(AppRoutes.appliancesScreen);
                  break;
                case 'inspections':
                  Get.toNamed(AppRoutes.inspectionsScreen);
                  break;
                case 'house_rules':
                  Get.toNamed(AppRoutes.houseRulesScreen);
                  break;
                case 'inventories':
                  Get.toNamed(AppRoutes.inventoryScreen);
                  break;
                case 'vault':
                  controller.openCertificateList(ComplianceType.otherDocuments);
                  break;
                case 'smart_reminders':
                  final prop = Get.isRegistered<PropertyDetailController>()
                      ? Get.find<PropertyDetailController>().property.value
                      : null;
                  if (Get.isRegistered<SmartRemindersController>()) {
                    Get.find<SmartRemindersController>()
                        .applyInitialPropertyFilter(prop, scoped: true);
                  }
                  Get.toNamed(AppRoutes.smartRemindersScreen, arguments: prop);
                  break;
                case 'bins':
                  if (Get.isRegistered<PropertyDetailController>()) {
                    Get.find<PropertyDetailController>().openBinsFromRecords();
                  }
                  break;
              }
            },
            child: Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomIconBadge(
                        icon: c.icon,
                        iconColor: c.iconColor,
                        backgroundColor: c.iconBg,
                        size: 36,
                        isCircle: false,
                        borderRadius: 10,
                        border: Border.all(
                          color: ConstColor.titleColor.withAlpha(30),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18.sp,
                        color: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                  const Spacer(),
                  CustomText(
                    title: c.title,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                  CustomText(
                    title: c.subtitle,
                    textSize: 10.sp,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
