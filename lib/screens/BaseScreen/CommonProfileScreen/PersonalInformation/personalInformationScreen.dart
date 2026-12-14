import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
// TODO: verify this path — the Text Form Field file location wasn't included in the shared files.
import '../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'controller/personalInformationController.dart';
import 'widget/personalInfoAvatarPicker.dart';
import 'widget/personalInfoDocumentTile.dart';

/// One Personal Information / Edit Profile screen for Landlord, Tenant and Contractor.
/// The fields shown come from [PersonalInformationController.fields] (driven by selectedUserRole).
class PersonalInformationScreen extends GetView<PersonalInformationController> {
  const PersonalInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fields = controller.fields;

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(title: "Personal Information"),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(() {
                  if (controller.isLoading.value &&
                      (controller.textControllers['fullName']?.text.isEmpty ??
                          true)) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: ConstColor.primaryColor,
                        ),
                      ),
                    );
                  }
                  return PersonalInfoAvatarPicker(
                    file: controller.avatarFile.value,
                    url: controller.avatarUrl,
                    name: controller.textControllers['fullName']?.text,
                    onTap: controller.pickAvatar,
                  );
                }),
                SizedBox(height: 20.h),
                for (int i = 0; i < fields.length; i++)
                  _buildField(fields[i], isLast: i == fields.length - 1),
                SizedBox(height: 20.h),
                Obx(
                  () => CustomElevatedButton(
                    onPressed: controller.onSave,
                    child: controller.isSaving.value
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : CustomText(
                            title: 'Save Changes',
                            textColor: Colors.white,
                            textSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(ProfileFieldModel field, {required bool isLast}) {
    switch (field.type) {
      case ProfileFieldType.document:
        return Obx(
              () => PersonalInfoDocumentTile(
            label: field.label,
            required: field.required,
            fileName: controller.documentName.value,
            hasError: controller.documentError.value,
            onTap: controller.pickDocument,
          ),
        );

      case ProfileFieldType.date:
        return CustomTextFormField(
          fromTitle: field.label,
          textController: controller.textControllers[field.key],
          readOnly: true,
          onTap: () => controller.pickDate(field),
          suffixIcon: Icon(Icons.calendar_today_outlined, size: 18.sp, color: ConstColor.bodyColor),
          validator: (value) => controller.validate(field, value),
        );

      case ProfileFieldType.email:
      case ProfileFieldType.phone:
      case ProfileFieldType.text:
        return CustomTextFormField(
          fromTitle: field.label,
          textController: controller.textControllers[field.key],
          keyboardType: _keyboardFor(field.type),
          minLines: 1,
          maxLine: field.multiline ? 5 : 1,
          textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
          validator: (value) => controller.validate(field, value),
        );
    }
  }

  TextInputType? _keyboardFor(ProfileFieldType type) {
    switch (type) {
      case ProfileFieldType.email:
        return TextInputType.emailAddress;
      case ProfileFieldType.phone:
        return TextInputType.phone;
      default:
        return null;
    }
  }
}