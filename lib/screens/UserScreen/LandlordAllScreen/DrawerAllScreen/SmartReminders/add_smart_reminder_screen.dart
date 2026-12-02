// lib/screens/UserScreen/LandlordAllScreen/SmartReminders/add_smart_reminder_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../models/property_model.dart';
import '../../../../../widget/CustomDateField/custom_date_field.dart';
import '../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/smart_reminders_controller.dart';

class AddSmartReminderScreen extends GetView<SmartRemindersController> {
  const AddSmartReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isEdit = controller.formMode.value == 'edit';
      final saving = controller.isSaving.value;

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: isEdit ? 'Edit Smart Reminder' : 'Add Smart Reminder',
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              CustomTextFormField(
                fromTitle: ConstString.titleField,
                textController: controller.titleController,
                hintText: CustomText(
                  title: ConstString.titleFieldHint,
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              Builder(
                builder: (context) {
                  final selected = controller.formProperty.value;
                  final dropdownValue = (selected != null &&
                          controller.propertyList
                              .any((p) => p.id == selected.id))
                      ? controller.propertyList
                          .firstWhere((p) => p.id == selected.id)
                      : null;
                  return CustomDropdownField<PropertyModel>(
                    label: ConstString.property,
                    value: dropdownValue,
                    hintText: ConstString.selectProperty,
                    items: controller.propertyList
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: CustomText(title: p.name, textSize: 14.sp),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => controller.formProperty.value = v,
                  );
                },
              ),
              SizedBox(height: 10.h),
              CustomDateField(
                label: ConstString.dueDateField,
                date: controller.formDueDate.value,
                onDateChanged: (d) => controller.formDueDate.value = d,
              ),
              SizedBox(height: 10.h),
              CustomTextFormField(
                fromTitle: ConstString.notes,
                textController: controller.noteController,
                hintText: CustomText(
                  title: 'Optional note for this reminder',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
                maxLine: 4,
                minLines: 3,
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                onPressed: saving ? null : controller.saveReminder,
                child: saving
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : CustomText(
                        title: ConstString.saveSmartReminder,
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
