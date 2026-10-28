// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/add_unit_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/unit_detail_controller.dart';

class AddUnitScreen extends GetView<UnitDetailController> {
  const AddUnitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: ConstString.addUnit),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              if (controller.selectedProperty.value != null) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: ConstColor.primaryColor.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: ConstColor.primaryColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.apartment_rounded,
                          color: ConstColor.primaryColor,
                          size: 24.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: 'Property',
                              textSize: 11.sp,
                              textColor: ConstColor.bodyColor,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(height: 2.h),
                            CustomText(
                              title: controller.selectedProperty.value!.name,
                              textSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                            ),
                            if (controller.selectedProperty.value!.address != null &&
                                controller.selectedProperty.value!.address!.isNotEmpty) ...[
                              SizedBox(height: 2.h),
                              CustomText(
                                title: controller.selectedProperty.value!.address!,
                                textSize: 11.sp,
                                textColor: ConstColor.bodyColor,
                                maxLine: 1,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: ConstColor.tenantIconBg,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 12.sp, color: ConstColor.tenantIconColor),
                            SizedBox(width: 4.w),
                            CustomText(
                              title: 'Selected',
                              textSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.tenantIconColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
              ] else ...[
                CustomDropdownField<PropertyModel>(
                  label: 'Property',
                  value: controller.selectedProperty.value,
                  hintText: 'Select property',
                  items: controller.propertyList
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: CustomText(title: p.name, textSize: 14.sp),
                          ))
                      .toList(),
                  onChanged: (p) {
                    controller.selectedProperty.value = p;
                    if (p != null) controller.propertyId.value = p.id;
                  },
                ),
                SizedBox(height: 12.h),
              ],
              if (controller.formPhotoPaths.isNotEmpty) ...[
                SizedBox(
                  height: 80.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.formPhotoPaths.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8.w),
                    itemBuilder: (context, index) {
                      final path = controller.formPhotoPaths[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: Stack(
                          children: [
                            AppImage(
                              filePath: path,
                              width: 80.w,
                              height: 80.h,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 3.h,
                              right: 3.w,
                              child: GestureDetector(
                                onTap: () => controller.removePhoto(index, forForm: true),
                                child: CircleAvatar(
                                  radius: 11.r,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 13.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 10.h),
              ],
              GestureDetector(
                onTap: () => controller.addUnitPhoto(forForm: true),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 18.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: ConstColor.primaryColor.withAlpha(60)),
                    borderRadius: BorderRadius.circular(12.r),
                    color: ConstColor.infoBg,
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.add_photo_alternate_outlined,
                          color: ConstColor.primaryColor, size: 24.sp),
                      SizedBox(height: 6.h),
                      CustomText(
                        title: 'Add flat photos (optional)',
                        textSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: CustomText(
                          title: 'Tap to select photos from gallery or camera.',
                          textSize: 11.sp,
                          textColor: ConstColor.bodyColor,
                          textAlign: TextAlign.center,
                          maxLine: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              CustomTextFormField(
                fromTitle: 'Unit name',
                textController: controller.unitNameController,
                hintText: CustomText(
                  title: 'e.g. Flat 3B',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              CustomTextFormField(
                fromTitle: 'Rent per month (£)',
                textController: controller.rentController,
                keyboardType: TextInputType.number,
                numeric: true,
                hintText: CustomText(
                  title: 'e.g. 1200',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: 'Beds',
                      textController: controller.bedsController,
                      keyboardType: TextInputType.number,
                      numeric: true,
                      hintText: CustomText(
                        title: 'e.g. 2',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: 'Baths',
                      textController: controller.bathsController,
                      keyboardType: TextInputType.number,
                      numeric: true,
                      hintText: CustomText(
                        title: 'e.g. 1',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: 'Sq ft',
                      textController: controller.sqftController,
                      keyboardType: TextInputType.number,
                      numeric: true,
                      hintText: CustomText(
                        title: 'e.g. 850',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownField<int>(
                      label: 'Floor',
                      value: controller.formFloorNumber.value,
                      hintText: 'Select floor',
                      items: List.generate(
                        21,
                        (i) => DropdownMenuItem(
                          value: i,
                          child: CustomText(
                            title: i == 0
                                ? 'Ground (0)'
                                : (i == 1
                                    ? '1st Floor (1)'
                                    : (i == 2
                                        ? '2nd Floor (2)'
                                        : (i == 3
                                            ? '3rd Floor (3)'
                                            : '$i-th Floor ($i)'))),
                            textSize: 14.sp,
                          ),
                        ),
                      ),
                      onChanged: (v) => controller.formFloorNumber.value = v,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: 'Floor note',
                      textController: controller.floorNoteController,
                      hintText: CustomText(
                        title: 'e.g. Third floor, east facing',
                        textColor: ConstColor.bodyColor,
                        textSize: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              CustomDropdownField<String>(
                label: 'Unit type',
                value: controller.formUnitTypeStr.value,
                hintText: 'Select unit type',
                items: const [
                  'Apartment',
                  'Flat',
                  'Studio',
                  'Room',
                  'Maisonette',
                  'Penthouse',
                  'Duplex',
                  'Other',
                ]
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: CustomText(title: t, textSize: 14.sp),
                        ))
                    .toList(),
                onChanged: (v) =>
                    controller.formUnitTypeStr.value = v ?? 'Apartment',
              ),
              SizedBox(height: 10.h),
              CustomDropdownField<String>(
                label: 'Furnished',
                value: controller.formFurnishedStr.value,
                hintText: 'Select furnished',
                items: [
                  DropdownMenuItem(
                      value: 'furnished',
                      child: CustomText(title: 'Furnished', textSize: 14.sp)),
                  DropdownMenuItem(
                      value: 'unfurnished',
                      child: CustomText(title: 'Unfurnished', textSize: 14.sp)),
                  DropdownMenuItem(
                      value: 'part_furnished',
                      child:
                          CustomText(title: 'Part furnished', textSize: 14.sp)),
                ],
                onChanged: (v) =>
                    controller.formFurnishedStr.value = v ?? 'furnished',
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                onPressed: controller.canSubmitUnitRx.value &&
                        !controller.isSubmittingUnit.value
                    ? controller.submitAddUnit
                    : null,
                child: CustomText(
                  title: controller.isSubmittingUnit.value
                      ? ConstString.saving
                      : 'Save unit',
                  textColor: Colors.white,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}