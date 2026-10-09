import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';

import '../../../../../../widget/text/custom_text.dart';

class MaintenanceIssueContrller extends GetxController {
  late Rx<MaintenanceIssueModel> issue;

  final List<ContractorModel> suggestedContractors = const [
    ContractorModel(
      id: 'c1',
      name: 'Electric Fix',
      roleLabel: 'Electrician',
      roleColor: ConstColor.contractorIconColor,
      avatarUrl: 'assets/images/home_screen_property.png',
    ),
    ContractorModel(
      id: 'c2',
      name: 'Heating Co.',
      roleLabel: 'Heating engineer',
      roleColor: ConstColor.contractorIconColor,
      avatarUrl: 'assets/images/home_screen_property.png',
    ),
    ContractorModel(
      id: 'c3',
      name: 'Plumber Pro',
      roleLabel: 'Plumber',
      roleColor: ConstColor.primaryColor,
      avatarUrl: 'assets/images/home_screen_property.png',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is MaintenanceIssueModel) {
      issue = (Get.arguments as MaintenanceIssueModel).obs;
    } else {
      issue = MaintenanceIssueModel(
        id: '1',
        refCode: '#REQ-009',
        title: 'Bathroom basin cracked',
        description:
            'Crack in the bathroom basin — water pooling on the vanity. Tenant says it worsened overnight.',
        propertyName: '12 Park Lane',
        unitLabel: 'Flat 2A',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        issueType: const IssueTypeModel(
          id: 'plumbing',
          label: 'Plumbing',
          color: ConstColor.primaryColor,
          bg: Color(0xFFEFF6FF),
        ),
        priority: IssuePriority.urgent,
        status: IssueStatus.open,
        photoUrls: [
          'assets/images/home_screen_property.png',
          'assets/images/home_screen_property.png',
        ],
        videoCount: 1,
        reportedAgoLabel: '4h ago',
        tenantPays: true,
        isTenantReported: true,
      ).obs;
    }
  }

  void assignContractor(ContractorModel contractor) {
    issue.value = issue.value.copyWith(
      status: IssueStatus.assigned,
      assignedContractor: contractor,
      visitLabel: 'Visit Mar 12, 3:00 pm',
    );
    issue.refresh();
  }

  void showCancelBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              title: 'Cancel Issue',
              textSize: 18.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
            SizedBox(height: 8.h),
            CustomText(
              title: 'Cancel "${issue.value.title}"?',
              textSize: 14.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: CustomText(
                      title: 'Cancel',
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.titleColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(); // close bottom sheet
                      Get.back(); // return to previous screen
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: ConstColor.errorColor,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: CustomText(
                      title: 'Cancel issue',
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      textColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
