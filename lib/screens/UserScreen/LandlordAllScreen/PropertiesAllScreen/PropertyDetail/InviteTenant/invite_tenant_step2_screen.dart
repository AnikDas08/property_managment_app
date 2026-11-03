// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/invite_tenant_step2_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/CustomDateField/custom_date_field.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/property_detail_model.dart';
import 'invite_tenant_step1_screen.dart';

class InviteTenantStep2Screen extends GetView<PropertyDetailController> {
  const InviteTenantStep2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final property = controller.property.value;
      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: ConstString.inviteTenant),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              if (property != null) PropertyHeaderForInvite(property: property),
              SizedBox(height: 14.h),
              const StepProgressForInvite(step: 2),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                margin: EdgeInsets.only(bottom: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: ConstColor.dividerColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.payments_outlined, size: 20.sp, color: ConstColor.primaryColor),
                        SizedBox(width: 8.w),
                        CustomText(
                          title: 'Flat Rent (Fixed)',
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.titleColor,
                        ),
                      ],
                    ),
                    CustomText(
                      title: '£${controller.inviteRent.value.isNotEmpty ? controller.inviteRent.value : (controller.flatRentController.text.isNotEmpty ? controller.flatRentController.text : '0')}/mo',
                      textSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.primaryColor,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(child: CustomDateField(label: ConstString.leaseStart, date: controller.leaseStartDate.value, onTap: () => controller.pickLeaseDate(context, controller.leaseStartDate))),
                  SizedBox(width: 12.w),
                  Expanded(child: CustomDateField(label: ConstString.leaseEnd, date: controller.leaseEndDate.value, onTap: () => controller.pickLeaseDate(context, controller.leaseEndDate))),
                ],
              ),
              SizedBox(height: 10.h),
              CustomText(title: ConstString.depositAndPayments, textSize: 14.sp, fontWeight: FontWeight.w700, textColor: ConstColor.titleColor),
              SizedBox(height: 10.h),
              CustomTextFormField(
                fromTitle: ConstString.securityDepositLabel,
                textController: controller.securityDepositController,
                keyboardType: TextInputType.number,
                numeric: true,
                hintText: CustomText(
                  title: controller.inviteRent.value.isNotEmpty ? '£${controller.inviteRent.value}' : '£1,200',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              CustomTextFormField(
                fromTitle: ConstString.advanceRentLabel,
                textController: controller.advanceRentController,
                keyboardType: TextInputType.number,
                numeric: true,
                hintText: CustomText(
                  title: controller.inviteRent.value.isNotEmpty ? '£${controller.inviteRent.value}' : '£1,200',
                  textColor: ConstColor.bodyColor,
                  textSize: 14.sp,
                ),
              ),
              CustomDropdownField<DepositScheme>(
                label: ConstString.depositProtectionScheme,
                value: controller.inviteDepositScheme.value,
                hintText: ConstString.depositProtectionScheme,
                items: DepositScheme.values.map((s) => DropdownMenuItem(value: s, child: CustomText(title: s.label, textSize: 14.sp))).toList(),
                onChanged: (v) => controller.inviteDepositScheme.value = v,
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                onPressed: controller.goToInviteStep3,
                child: CustomText(title: ConstString.continueLabel, textColor: Colors.white, textSize: 14.sp, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    });
  }
}
