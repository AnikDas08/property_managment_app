// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/service_edit_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/service_model.dart';
import '../widget/bin_schedule_section.dart';

class ServiceEditScreen extends StatefulWidget {
  const ServiceEditScreen({super.key});

  @override
  State<ServiceEditScreen> createState() => _ServiceEditScreenState();
}

class _ServiceEditScreenState extends State<ServiceEditScreen> {
  final PropertyDetailController controller = Get.find<PropertyDetailController>();
  final Map<String, TextEditingController> _textControllers = {};

  @override
  void initState() {
    super.initState();
    for (var field in controller.editingFields) {
      if (field.dropdownOptions == null) {
        _textControllers[field.key] = TextEditingController(text: field.value);
      }
    }
  }

  @override
  void dispose() {
    for (var c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSave() {
    // Sync text controllers with field values
    for (var field in controller.editingFields) {
      if (_textControllers.containsKey(field.key)) {
        field.value = _textControllers[field.key]!.text;
      }
    }
    controller.saveServiceEdit();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final service = controller.selectedService.value;
      if (service == null) return const Scaffold(body: SizedBox.shrink());

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: service.type.editTitle),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              Row(
                children: [
                  Icon(
                    service.type.icon,
                    size: 18.sp,
                    color: ConstColor.primaryColor,
                  ),
                  SizedBox(width: 8.w),
                  CustomText(
                    title: service.type.label,
                    textSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              // Council: the Bins section is shown last, after the photo.
              ...controller.editingFields
                  .where((field) => !(service.type == ServiceType.council &&
                      field.key == 'bins'))
                  .map((field) {
                if (field.dropdownOptions != null) {
                  final matching = field.dropdownOptions!.firstWhereOrNull(
                    (o) =>
                        o.toLowerCase() == field.value.trim().toLowerCase() ||
                        o.toLowerCase().replaceAll(' ', '_') ==
                            field.value.trim().toLowerCase(),
                  );
                  final selectedValue = matching ??
                      (field.dropdownOptions!.contains(field.value)
                          ? field.value
                          : null);

                  return Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: CustomDropdownField<String>(
                      label: field.label,
                      value: selectedValue,
                      hintText: field.label,
                      items: field.dropdownOptions!
                          .map(
                            (o) => DropdownMenuItem(
                              value: o,
                              child: CustomText(title: o, textSize: 14.sp),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        field.value = v ?? '';
                      },
                    ),
                  );
                }

                final textCtrl = _textControllers.putIfAbsent(
                  field.key,
                  () => TextEditingController(text: field.value),
                );

                return CustomTextFormField(
                  fromTitle: field.label,
                  textController: textCtrl,
                  maxLine: field.isMultiline ? 3 : 1,
                  minLines: field.isMultiline ? 3 : null,
                  onChanged: (v) => field.value = v,
                );
              }),
              SizedBox(height: 12.h),
              if (service.type == ServiceType.gas)
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Photos',
                            textSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                          ),
                          if (controller.isDeletingServicePhoto.value)
                            SizedBox(
                              width: 16.r,
                              height: 16.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ConstColor.primaryColor,
                              ),
                            )
                          else if (controller.editingPhotoPaths.isNotEmpty)
                            CustomText(
                              title:
                                  '${controller.editingPhotoPaths.length} selected',
                              textSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              textColor: ConstColor.primaryColor,
                            ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      if (controller.editingPhotoPaths.isNotEmpty) ...[
                        SizedBox(
                          height: 96.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: controller.editingPhotoPaths.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(width: 8.w),
                            itemBuilder: (context, index) {
                              final photo = controller.editingPhotoPaths[index];
                              final isNetwork =
                                  photo.startsWith('http') || photo.startsWith('/');

                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  GestureDetector(
                                    onTap: () => FullScreenImageViewer.show(
                                      photo,
                                      title:
                                          '${service.type.label} (${index + 1}/${controller.editingPhotoPaths.length})',
                                      gallery: controller.editingPhotoPaths,
                                      initialIndex: index,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12.r),
                                      child: AppImage(
                                        url: isNetwork ? photo : null,
                                        filePath: !isNetwork ? photo : null,
                                        width: 96.w,
                                        height: 96.h,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4.h,
                                    right: 4.w,
                                    child: GestureDetector(
                                      onTap: controller.isDeletingServicePhoto.value
                                          ? null
                                          : () => controller.removeEditingPhoto(index),
                                      child: Container(
                                        padding: EdgeInsets.all(3.r),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(170),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: 13.sp,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],
                      CustomElevatedButton(
                        onPressed: controller.pickServicePhotos,
                        color: ConstColor.infoBg,
                        elevation: 0,
                        icon: Icon(
                          Icons.add_photo_alternate_outlined,
                          color: ConstColor.primaryColor,
                          size: 18.sp,
                        ),
                        child: CustomText(
                          title: controller.editingPhotoPaths.isEmpty
                              ? 'Upload Photos'
                              : 'Add More Photos',
                          textColor: ConstColor.primaryColor,
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      CustomText(
                        title:
                            'Upload multiple photos (meters, readings, serial numbers, valves, etc.)',
                        textSize: 11.sp,
                        textColor: ConstColor.bodyColor,
                        textAlign: TextAlign.center,
                        maxLine: 2,
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomText(
                        title: ConstString.changePhoto,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      SizedBox(height: 8.h),
                      if (controller.editingPhotoPath.value != null &&
                          controller.editingPhotoPath.value!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Builder(
                            builder: (context) {
                              final photo = controller.editingPhotoPath.value!;
                              final isNetwork =
                                  photo.startsWith('http') || photo.startsWith('/');
                              return AppImage(
                                url: isNetwork ? photo : null,
                                filePath: !isNetwork ? photo : null,
                                width: double.infinity,
                                height: 140.h,
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 8.h),
                      ],
                      CustomElevatedButton(
                        onPressed: controller.pickServicePhoto,
                        color: ConstColor.infoBg,
                        elevation: 0,
                        icon: Icon(
                          Icons.edit_outlined,
                          color: ConstColor.primaryColor,
                          size: 18.sp,
                        ),
                        child: CustomText(
                          title: ConstString.changePhoto,
                          textColor: ConstColor.primaryColor,
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      CustomText(
                        title: ConstString.uploadPhotoHint,
                        textSize: 11.sp,
                        textColor: ConstColor.bodyColor,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              if (service.type == ServiceType.council &&
                  controller.editingFields.any((f) => f.key == 'bins')) ...[
                SizedBox(height: 16.h),
                Obx(() {
                  final bins = controller.editingBins.toList();
                  return BinScheduleEditSection(
                    bins: bins,
                    onChanged: () => controller.editingBins.refresh(),
                  );
                }),
              ],
              SizedBox(height: 20.h),
              CustomElevatedButton(
                onPressed: controller.isSavingService.value ? null : _onSave,
                icon: controller.isSavingService.value
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : null,
                child: CustomText(
                  title: controller.isSavingService.value
                      ? ConstString.saving
                      : ConstString.saveChanges,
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
}
