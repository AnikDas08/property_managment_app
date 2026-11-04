// lib/screens/UserScreen/LandlordAllScreen/SmartReminders/smart_reminder_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/DetailRow/detail_row.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/smart_reminders_controller.dart';

class SmartReminderDetailScreen extends GetView<SmartRemindersController> {
  const SmartReminderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final r = controller.selectedReminder.value;
      if (r == null) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: ConstColor.primaryColor),
          ),
        );
      }

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: r.title,
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => controller.openEdit(r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: ConstColor.dividerColor),
                      ),
                      child: CustomText(
                        title: ConstString.edit,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.all(16.r),
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: ConstColor.titleColor.withAlpha(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        DetailRow(
                          label: ConstString.titleField,
                          value: r.title,
                        ),
                        DetailRow(
                          label: ConstString.property,
                          value: r.propertyName.isEmpty ? '—' : r.propertyName,
                        ),
                        DetailRow(
                          label: ConstString.dueDateField,
                          value: r.expiryDateLabel,
                        ),
                        DetailRow(
                          label: ConstString.statusLabel,
                          value: r.daysLateLabel,
                          isLast: r.note == null || r.note!.isEmpty,
                        ),
                        if (r.note != null && r.note!.isNotEmpty)
                          DetailRow(
                            label: ConstString.notes,
                            value: r.note!,
                            isLast: true,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  CustomElevatedButton(
                    elevation: 0,
                    onPressed: controller.isDeleting.value
                        ? null
                        : () => controller.confirmDeleteReminder(r.id),
                    isOutLined: true,
                    outLineColour: ConstColor.errorColor,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: ConstColor.errorColor,
                      size: 18.sp,
                    ),
                    child: CustomText(
                      title: ConstString.delete,
                      textColor: ConstColor.errorColor,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (controller.isLoadingDetail.value)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    color: ConstColor.primaryColor,
                    backgroundColor: ConstColor.infoBg,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}
