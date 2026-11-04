// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/appliances_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/AppLoader/app_loader.dart';
import '../../../../../../widget/AssetRecordDialogs/asset_record_dialogs.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/asset_records_controller.dart';
import 'model/asset_record_model.dart';

class AppliancesScreen extends StatelessWidget {
  const AppliancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      AssetRecordsController(AssetRecordType.appliance),
      tag: 'appliance',
    );
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: 'Appliances',
        actions: [
          GestureDetector(
            onTap: () => AssetRecordDialogs.showEdit(null, controller),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: ConstColor.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 16.sp,
                    color: Colors.white,
                  ),
                  SizedBox(width: 4.w),
                  CustomText(
                    title: 'Add',
                    textSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            Container(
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
                    children: [
                      Icon(
                        Icons.apartment_rounded,
                        size: 16.sp,
                        color: ConstColor.titleColor,
                      ),
                      SizedBox(width: 6.w),
                      CustomText(
                        title: 'Select Flat',
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  CustomDropdownField<FlatFilterModel>(
                    value: controller.selectedFlatFilter.value,
                    items: controller.flatFilters
                        .map(
                          (f) => DropdownMenuItem(
                            value: f,
                            child: CustomText(title: f.label, textSize: 14.sp),
                          ),
                        )
                        .toList(),
                    onChanged: controller.selectFlatFilter,
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            CustomText(
              title:
                  '${(controller.selectedFlatFilter.value?.label ?? 'FLAT').toUpperCase()} APPLIANCES (${controller.filteredRecords.length})',
              textSize: 10.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.bodyColor,
              letterSpacing: 0.4,
            ),
            SizedBox(height: 10.h),
            if (controller.isLoading.value)
              Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: const Center(child: AppLoader()),
              )
            else if (controller.filteredRecords.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 24.h),
                child: Center(
                  child: CustomText(
                    title: 'No appliances found',
                    textSize: 13.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                ),
              )
            else
              ...controller.filteredRecords.map(
                (r) => Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _ApplianceTile(record: r, controller: controller),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ApplianceTile extends StatelessWidget {
  const _ApplianceTile({required this.record, required this.controller});

  final AssetRecordModel record;
  final AssetRecordsController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AssetRecordDialogs.showDetail(record, controller),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: record.photoPath != null && record.photoPath!.isNotEmpty
                  ? GestureDetector(
                      onTap: () => FullScreenImageViewer.show(
                        record.photoPath!,
                        title: record.name,
                      ),
                      child: AppImage(
                        path: record.photoPath,
                        width: 52.r,
                        height: 52.r,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      width: 52.r,
                      height: 52.r,
                      color: ConstColor.dividerColor,
                      child: Icon(
                        Icons.build_circle_outlined,
                        color: ConstColor.bodyColor,
                        size: 22.sp,
                      ),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: record.name,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (record.secondaryLabel.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    CustomText(
                      title: record.secondaryLabel,
                      textSize: 12.sp,
                      textColor: ConstColor.bodyColor,
                      maxLine: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (record.expiryOrWarrantyLabel.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: ConstColor.dividerColor,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        title: record.expiryOrWarrantyLabel,
                        textSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.titleColor,
                        maxLine: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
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
