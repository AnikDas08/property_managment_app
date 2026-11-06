import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/ProfileAvatar/profile_avatar.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/viewAllContractorAssignController.dart';

class ViewAllContractorAssignScreen extends GetView<ViewAllContractorAssignController> {
  const ViewAllContractorAssignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ViewAllContractorAssignController>()) {
      Get.put(ViewAllContractorAssignController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.constructors,
        showBack: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //=========Search Bar=========//
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              child: CustomTextFormField(
                textController: controller.searchTextController,
                hintText: CustomText(
                  title: ConstString.searchContractorsHint,
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: ConstColor.bodyColor,
                ),
                borderRadius: 14,
                backgroundColor: Colors.white,
              ),
            ),

            //=========Suggested For Subtitle Row=========//
            Obx(
              () => Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 12.h),
                child: Row(
                  children: [
                    CustomText(
                      title: '${ConstString.suggestedForPrefix} ',
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                    CustomText(
                      title: controller.currentIssue.issueType.label,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    CustomText(
                      title: ' · ${controller.filteredContractors.length} ${ConstString.contractorsSuffix}',
                      textSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
            ),

            //=========Contractors List=========//
            Expanded(
              child: Obx(
                () => ListView.separated(
                  padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 24.h),
                  itemCount: controller.filteredContractors.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final contractor = controller.filteredContractors[index];
                    return _ContractorTile(
                      contractor: contractor,
                      onAssign: () => controller.assignContractor(contractor),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractorTile extends StatelessWidget {
  const _ContractorTile({
    required this.contractor,
    required this.onAssign,
  });

  final ContractorModel contractor;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: contractor.isSuggested ? ConstColor.primaryColor.withAlpha(100) : const Color(0xFFE2E8F0),
          width: contractor.isSuggested ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          ProfileAvatar(
            url: contractor.avatarUrl,
            name: contractor.name,
            size: 44,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        title: contractor.name,
                        textSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.titleColor,
                        maxLine: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (contractor.isSuggested) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: CustomText(
                          title: ConstString.suggested,
                          textSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: contractor.roleColor == ConstColor.primaryColor
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFFFFE4CC),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 11.sp,
                        color: contractor.roleColor,
                      ),
                      SizedBox(width: 3.w),
                      CustomText(
                        title: contractor.roleLabel,
                        textSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        textColor: contractor.roleColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          CustomElevatedButton(
            height: 36,
            width: 72,
            color: ConstColor.primaryColor,
            buttonBorderRadius: 10,
            horizontal: 0,
            vertical: 0,
            onPressed: onAssign,
            child: CustomText(
              title: ConstString.assign,
              textSize: 12.sp,
              fontWeight: FontWeight.w600,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
