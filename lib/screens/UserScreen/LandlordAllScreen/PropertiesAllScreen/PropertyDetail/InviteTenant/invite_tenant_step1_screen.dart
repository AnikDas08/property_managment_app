// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/invite_tenant_step1_screen.dart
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
import '../controller/property_detail_controller.dart';
import '../model/property_detail_model.dart';

class InviteTenantStep1Screen extends GetView<PropertyDetailController> {
  const InviteTenantStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final property = controller.property.value;
      final availableUnits = <UnitModel>[
        ...(controller.flats.isNotEmpty
            ? controller.flats
                .map((f) => UnitModel(id: f.id, label: f.displayTitle))
            : (property?.units ?? [])),
      ];

      UnitModel? selectedDropdownValue;
      if (controller.inviteUnit.value != null) {
        for (final u in availableUnits) {
          if (u.id == controller.inviteUnit.value!.id) {
            selectedDropdownValue = u;
            break;
          }
        }
        // Ensure locked / preselected flat appears even if floors list is empty
        if (selectedDropdownValue == null) {
          availableUnits.insert(0, controller.inviteUnit.value!);
          selectedDropdownValue = controller.inviteUnit.value;
        }
      }

      final flatLocked = controller.inviteFlatLocked.value;

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: ConstString.inviteTenant),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              if (property != null) PropertyHeaderForInvite(property: property),
              SizedBox(height: 14.h),
              const StepProgressForInvite(step: 1),
              SizedBox(height: 16.h),
              CustomDropdownField<UnitModel>(
                label: ConstString.selectFlat,
                value: selectedDropdownValue,
                hintText: ConstString.selectFlat,
                enabled: !flatLocked,
                items: availableUnits
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: CustomText(title: u.label, textSize: 14.sp),
                      ),
                    )
                    .toList(),
                onChanged: flatLocked
                    ? (_) {}
                    : (u) {
                        controller.inviteUnit.value = u;
                        if (u != null) {
                          UnitDetailModel? matched;
                          for (final f in controller.flats) {
                            if (f.id == u.id) {
                              matched = f;
                              break;
                            }
                          }
                          if (matched != null && matched.rent > 0) {
                            final rentStr = matched.rent.toInt().toString();
                            controller.flatRentController.text = rentStr;
                            controller.inviteRent.value = rentStr;
                            controller.securityDepositController.text = rentStr;
                            controller.advanceRentController.text = rentStr;
                          }
                        }
                      },
              ),
              CustomTextFormField(
                fromTitle: ConstString.emailAddressLabel,
                textController: controller.inviteEmailController,
                hintText: CustomText(
                  title: 'name@email.com',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) => controller.inviteEmail.value = v,
              ),
              Container(
                margin: EdgeInsets.only(top: 8.h, bottom: 8.h),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: controller.isCustomPassword.value
                        ? ConstColor.primaryColor
                        : ConstColor.dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: controller.isCustomPassword.value
                          ? ConstColor.primaryColor
                          : ConstColor.bodyColor,
                      size: 20.sp,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: 'Custom Password',
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            title: controller.isCustomPassword.value
                                ? 'Set password (minimum 8 characters)'
                                : 'Default password: 12345678',
                            textSize: 11.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: controller.isCustomPassword.value,
                      activeTrackColor: ConstColor.primaryColor,
                      onChanged: (val) {
                        controller.isCustomPassword.value = val;
                        if (!val) {
                          controller.invitePasswordController.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (controller.isCustomPassword.value) ...[
                CustomTextFormField(
                  fromTitle: 'Tenant Password',
                  textController: controller.invitePasswordController,
                  obscureText: !controller.isPasswordVisible.value,
                  hintText: CustomText(
                    title: 'Enter at least 8 characters',
                    textColor: ConstColor.bodyColor,
                    textSize: 14.sp,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isPasswordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: ConstColor.bodyColor,
                      size: 20.sp,
                    ),
                    onPressed: controller.togglePasswordVisibility,
                  ),
                ),
                SizedBox(height: 6.h),
              ],
              CustomTextFormField(
                fromTitle: ConstString.personalMessage,
                textController: controller.invitePersonalMessageController,
                hintText: CustomText(
                  title: ConstString.personalMessageHint,
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
                maxLine: 3,
                minLines: 3,
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                onPressed: controller.goToInviteStep2,
                child: CustomText(
                  title: ConstString.continueLabel,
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

class PropertyHeaderForInvite extends StatelessWidget {
  const PropertyHeaderForInvite({super.key, required this.property});

  final PropertyModel property;

  @override
  Widget build(BuildContext context) {
    String? photoUrl;
    if (property.photoUrls.isNotEmpty) {
      photoUrl = property.photoUrls.first;
    } else if (property.rawData != null) {
      final rawPhotos = property.rawData!['propertyPhotos'] ??
          property.rawData!['propertyPhoto'] ??
          property.rawData!['photos'];
      if (rawPhotos is List && rawPhotos.isNotEmpty) {
        photoUrl = rawPhotos.first?.toString();
      } else if (rawPhotos is String && rawPhotos.isNotEmpty) {
        photoUrl = rawPhotos;
      }
    }

    final hasPhoto = photoUrl != null &&
        photoUrl.isNotEmpty &&
        !photoUrl.toLowerCase().contains('null');

    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: hasPhoto
                ? AppImage(
                    url: photoUrl,
                    width: 56.r,
                    height: 56.r,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 56.r,
                    height: 56.r,
                    color: ConstColor.dividerColor.withAlpha(80),
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 28.sp,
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
                  title: property.name,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                  maxLine: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                CustomText(
                  title: property.address ?? '',
                  textSize: 11.sp,
                  textColor: ConstColor.bodyColor,
                  maxLine: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StepProgressForInvite extends StatelessWidget {
  const StepProgressForInvite({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (index) => Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index == 2 ? 0 : 4.w),
            height: 4.h,
            decoration: BoxDecoration(
              color: index < step
                  ? ConstColor.primaryColor
                  : ConstColor.dividerColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
        ),
      ),
    );
  }
}
