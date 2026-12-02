// lib/screens/UserScreen/LandlordAllScreen/Properties/property_form_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../models/property_model.dart';
import '../../../../../utils/date_input_formatter.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/properties_controller.dart';

class PropertyFormScreen extends GetView<PropertiesController> {
  const PropertyFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final infoOnly = controller.editInfoOnly.value;
      return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: infoOnly
            ? ConstString.propertyInformation
            : (controller.isEditing
                ? ConstString.editProperty
                : ConstString.addProperty),
      ),
      body: SafeArea(
        child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              // Photos only when adding — edit photos via Info → View all.
              if (!controller.isEditing) ...[
                CustomText(title: ConstString.photos, textSize: 15.sp, fontWeight: FontWeight.w700, textColor: ConstColor.titleColor),
                SizedBox(height: 10.h),
                if (controller.formPhotoPaths.isNotEmpty) ...[
                  SizedBox(
                    height: 90.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.formPhotoPaths.length,
                      separatorBuilder: (_, __) => SizedBox(width: 8.w),
                      itemBuilder: (context, index) {
                        final path = controller.formPhotoPaths[index];
                        final isNetwork = path.startsWith('http://') ||
                            path.startsWith('https://') ||
                            path.startsWith('/uploads');

                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: Stack(
                            children: [
                              AppImage(
                                url: isNetwork ? path : null,
                                filePath: !isNetwork ? path : null,
                                width: 90.w,
                                height: 90.h,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 4.h,
                                right: 4.w,
                                child: GestureDetector(
                                  onTap: () => controller.removePhoto(index),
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
                  onTap: () => _pickPhoto(controller),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: ConstColor.primaryColor.withAlpha(60)),
                      borderRadius: BorderRadius.circular(12.r),
                      color: ConstColor.infoBg.withAlpha(60),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, color: ConstColor.primaryColor, size: 28.sp),
                        SizedBox(height: 6.h),
                        CustomText(
                          title: controller.formPhotoPaths.isNotEmpty
                              ? 'Add more photos'
                              : ConstString.addPropertyPhotos,
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                        SizedBox(height: 4.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: CustomText(
                            title: ConstString.addPhotosHelper,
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
                SizedBox(height: 20.h),
              ],
            if (!controller.editInfoOnly.value) ...[
              CustomText(title: ConstString.propertyDetails, textSize: 15.sp, fontWeight: FontWeight.w700, textColor: ConstColor.titleColor),
              SizedBox(height: 10.h),
              CustomTextFormField(
                fromTitle: ConstString.propertyNameLabel,
                textController: controller.nameController,
                hintText: CustomText(title: ConstString.propertyNameHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
              ),
            ],
            CustomTextFormField(
              fromTitle: ConstString.streetAddress,
              textController: controller.addressController,
              hintText: CustomText(title: ConstString.streetAddressHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
            ),
            if (controller.editInfoOnly.value)
              CustomTextFormField(
                fromTitle: ConstString.postcode,
                textController: controller.postcodeController,
                hintText: CustomText(title: ConstString.postcodeHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: ConstString.postcode,
                      textController: controller.postcodeController,
                      hintText: CustomText(title: ConstString.postcodeHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: CustomTextFormField(
                      fromTitle: ConstString.floorsInBuilding,
                      textController: controller.floorsController,
                      keyboardType: TextInputType.number,
                      numeric: true,
                      hintText: CustomText(title: ConstString.floorsInBuildingHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
                    ),
                  ),
                ],
              ),
            SizedBox(height: 6.h),
            CustomDropdownField<PropertyType>(
              label: ConstString.propertyTypeLabel,
              value: controller.selectedFormPropertyType,
              hintText: controller.isEditing ? ConstString.selectType : ConstString.selectTypeOptional,
              items: controller.propertyTypes.map((t) => DropdownMenuItem(value: t, child: CustomText(title: t.name, textSize: 14.sp))).toList(),
              onChanged: (v) => controller.formPropertyType.value = v,
              onTap: () {
                if (controller.propertyTypes.isEmpty) {
                  controller.fetchPropertyTypes();
                }
              },
            ),
            if (!controller.editInfoOnly.value) ...[
              SizedBox(height: 10.h),
              Row(
                children: [
                  Checkbox(value: controller.isHmo.value, onChanged: (v) => controller.isHmo.value = v ?? false, activeColor: ConstColor.primaryColor),
                  Expanded(child: CustomText(title: ConstString.hmoLabel, textSize: 13.sp, textColor: ConstColor.titleColor, maxLine: 2)),
                ],
              ),
              CustomText(title: ConstString.hmoHelper, textSize: 11.sp, textColor: ConstColor.bodyColor, maxLine: 2),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.yearBuilt,
                    textController: controller.yearBuiltController,
                    keyboardType: TextInputType.number,
                    numeric: true,
                    hintText: CustomText(title: ConstString.yearBuiltHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.datePurchased,
                    textController: controller.datePurchasedController,
                    keyboardType: TextInputType.datetime,
                    numeric: true,
                    inputFormatters: [DateInputFormatter()],
                    onChanged: controller.onDatePurchasedChanged,
                    hintText: CustomText(title: 'DD/MM/YYYY', textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.valuation,
                    textController: controller.valuationController,
                    keyboardType: TextInputType.number,
                    numeric: true,
                    hintText: CustomText(title: ConstString.valuationHint, textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.valuationDate,
                    textController: controller.valuationDateController,
                    keyboardType: TextInputType.datetime,
                    numeric: true,
                    inputFormatters: [DateInputFormatter()],
                    onChanged: controller.onValuationDateChanged,
                    hintText: CustomText(title: 'DD/MM/YYYY', textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: CustomDropdownField<EpcRating>(
                    label: ConstString.epcRatingLabel,
                    value: controller.formEpcRating.value,
                    hintText: ConstString.selectRating,
                    items: EpcRating.values.map((r) => DropdownMenuItem(value: r, child: CustomText(title: r.label, textSize: 14.sp))).toList(),
                    onChanged: (v) => controller.formEpcRating.value = v,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.epcExpiry,
                    textController: controller.epcExpiryController,
                    keyboardType: TextInputType.datetime,
                    numeric: true,
                    inputFormatters: [DateInputFormatter()],
                    onChanged: controller.onEpcExpiryChanged,
                    hintText: CustomText(title: 'DD/MM/YYYY', textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    fromTitle: ConstString.insuranceRenewal,
                    textController: controller.insuranceRenewalController,
                    keyboardType: TextInputType.datetime,
                    numeric: true,
                    inputFormatters: [DateInputFormatter()],
                    onChanged: controller.onInsuranceRenewalChanged,
                    hintText: CustomText(title: 'DD/MM/YYYY', textColor: ConstColor.bodyColor, textSize: 14.sp),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomDropdownField<CouncilTaxBand>(
                    label: ConstString.councilTax,
                    value: controller.formCouncilTaxBand.value,
                    hintText: ConstString.selectBand,
                    items: CouncilTaxBand.values.map((b) => DropdownMenuItem(value: b, child: CustomText(title: b.label, textSize: 14.sp))).toList(),
                    onChanged: (v) => controller.formCouncilTaxBand.value = v,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            CustomText(title: '${ConstString.notesOptionalLabel} (optional)', textSize: 14.sp, fontWeight: FontWeight.w600),
            SizedBox(height: 8.h),
            CustomTextFormField(
              fromTitle: ConstString.buildingNotes,
              textController: controller.notesController,
              maxLine: 4,
              minLines: 4,
            ),
            SizedBox(height: 24.h),
            CustomElevatedButton(
              onPressed: controller.canSubmitRx.value && !controller.isSubmitting.value ? controller.submitProperty : null,
              child: CustomText(
                title: controller.isSubmitting.value ? ConstString.saving : (controller.isEditing ? ConstString.saveChanges : ConstString.saveProperty),
                textColor: Colors.white,
                textSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
    });
  }

  Future<void> _pickPhoto(PropertiesController controller) async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) controller.addPickedPhoto(file.path);
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isNotEmpty) {
          for (var f in files) {
            controller.addPickedPhoto(f.path);
          }
        }
      },
    );
  }
}