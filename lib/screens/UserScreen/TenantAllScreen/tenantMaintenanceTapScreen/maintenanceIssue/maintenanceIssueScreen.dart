import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/ProfileAvatar/profile_avatar.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/maintenanceIssueContrller.dart';

class MaintenanceIssueScreen extends GetView<MaintenanceIssueContrller> {
  const MaintenanceIssueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MaintenanceIssueContrller>()) {
      Get.put(MaintenanceIssueContrller());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.maintenanceIssue,
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (controller.issueId.value.isNotEmpty) {
              await controller.fetchIssueDetails(controller.issueId.value);
            }
          },
          child: Obx(() {
            if (controller.isLoading.value) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 250.h),
                  const Center(child: CircularProgressIndicator()),
                ],
              );
            }

            final issue = controller.issue.value;
            final isAssigned = issue.assignedContractor != null || issue.status == IssueStatus.assigned;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
              children: [
                //=========Top Status Badges=========//
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: ConstColor.errorBg,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 14.sp,
                            color: ConstColor.errorColor,
                          ),
                          SizedBox(width: 4.w),
                          CustomText(
                            title: ConstString.highPriority,
                            textSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.errorColor,
                          ),
                        ],
                      ),
                    ),
                    if (isAssigned) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: CustomText(
                          title: ConstString.assigned,
                          textSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 12.h),

                //=========Property / Tenant Info Header Card (when assigned)=========//
                if (isAssigned) ...[
                  _buildTenantHeaderCard(issue),
                  SizedBox(height: 12.h),
                ],

                //=========Main Issue Details Card=========//
                _buildMainIssueCard(issue),
                SizedBox(height: 16.h),

                //=========Progress Stepper Card=========//
                _buildProgressCard(issue),
                SizedBox(height: 16.h),

                //=========Contractor Section (Assigning vs Assigned)=========//
                if (!isAssigned) ...[
                  _buildAssignContractorSection(),
                ] else ...[
                  _buildAssignedContractorCard(
                    issue.assignedContractor ??
                        const ContractorModel(
                          id: 'c',
                          name: 'Assigned Contractor',
                          roleLabel: 'Contractor',
                          roleColor: ConstColor.primaryColor,
                        ),
                    issue.visitLabel,
                  ),
                ],

                SizedBox(height: 24.h),

                //=========Cancel Action Button=========//
                Center(
                  child: GestureDetector(
                    onTap: controller.showCancelDialog,
                    child: CustomText(
                      title: ConstString.cancelIssue,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.errorColor,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTenantHeaderCard(MaintenanceIssueModel issue) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: AppImage(
              path: controller.propertyImage.value.isNotEmpty
                  ? controller.propertyImage.value
                  : 'assets/images/home_screen_property.png',
              width: 50.r,
              height: 50.r,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 13.sp, color: ConstColor.bodyColor),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: CustomText(
                        title: '${issue.propertyName}, ${issue.unitLabel}',
                        textSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.titleColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 13.sp, color: ConstColor.bodyColor),
                    SizedBox(width: 4.w),
                    CustomText(
                      title: issue.tenantName,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(Icons.phone_outlined, size: 13.sp, color: ConstColor.bodyColor),
                    SizedBox(width: 4.w),
                    CustomText(
                      title: issue.tenantPhone,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 18.sp,
              color: ConstColor.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainIssueCard(MaintenanceIssueModel issue) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Tag
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: CustomText(
              title: issue.issueType.label,
              textSize: 11.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.primaryColor,
            ),
          ),
          SizedBox(height: 10.h),

          // Header Row with Wrench Icon & Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.build_rounded,
                  size: 18.sp,
                  color: ConstColor.primaryColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: issue.title,
                      textSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      title: 'Reported ${issue.reportedAgoLabel} · ${issue.refCode}',
                      textSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Description
          CustomText(
            title: issue.description,
            textSize: 13.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.titleColor,
            textHeight: 1.4,
            maxLine: 10,
          ),
          SizedBox(height: 14.h),

          // Photos Header
          CustomText(
            title: 'Photos (${issue.photoUrls.length} · ${issue.videoCount} video)',
            textSize: 12.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 8.h),

          // Photos Horizontal List (maintenance attachments only)
          if (issue.photoUrls.isEmpty && issue.videoCount == 0)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 24.sp,
                    color: ConstColor.bodyColor,
                  ),
                  SizedBox(height: 6.h),
                  CustomText(
                    title: 'No photos were uploaded for this issue',
                    textSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    textColor: ConstColor.bodyColor,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
          SizedBox(
            height: 70.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: issue.photoUrls.length + (issue.videoCount > 0 ? 1 : 0),
              separatorBuilder: (context, index) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                if (index < issue.photoUrls.length) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: AppImage(
                      path: issue.photoUrls[index],
                      width: 70.w,
                      height: 70.h,
                      fit: BoxFit.cover,
                    ),
                  );
                }
                return Container(
                  width: 70.w,
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28.sp,
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12.h),

          // Tenant pays tag
          if (issue.tenantPays)
            CustomText(
              title: ConstString.tenantPays,
              textSize: 11.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
            ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(MaintenanceIssueModel issue) {
    final stepIndex = (issue.assignedContractor != null || issue.status == IssueStatus.assigned) ? 1 : 0;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: ConstString.progress,
            textSize: 14.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 16.h),
          _ProgressStepperWidget(
            currentIndex: stepIndex,
            reportedAgo: issue.reportedAgoLabel,
            contractorName: issue.assignedContractor?.name,
          ),
        ],
      ),
    );
  }

  Widget _buildAssignContractorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              title: ConstString.assignContractor,
              textSize: 14.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
            GestureDetector(
              onTap: () {
                Get.toNamed(
                  AppRoutes.tenantViewAllContractorAssignScreen,
                  arguments: controller.issue.value,
                );
              },
              child: CustomText(
                title: ConstString.viewAll,
                textSize: 12.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.primaryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        CustomText(
          title: '${ConstString.suggestedForPrefix} ${controller.issue.value.issueType.label}',
          textSize: 11.sp,
          fontWeight: FontWeight.w400,
          textColor: ConstColor.bodyColor,
        ),
        SizedBox(height: 10.h),
        controller.suggestedContractors.isEmpty
            ? Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: CustomText(
                  title: 'No suggested contractors available',
                  textSize: 12.sp,
                  textColor: ConstColor.bodyColor,
                ),
              )
            : Column(
                children: controller.suggestedContractors.take(3).map(
                  (contractor) => Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          ProfileAvatar(
                            url: contractor.avatarUrl,
                            name: contractor.name,
                            size: 40,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  title: contractor.name,
                                  textSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  textColor: ConstColor.titleColor,
                                ),
                                SizedBox(height: 2.h),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.build_outlined,
                                        size: 10.sp,
                                        color: ConstColor.primaryColor,
                                      ),
                                      SizedBox(width: 3.w),
                                      CustomText(
                                        title: contractor.roleLabel,
                                        textSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                        textColor: ConstColor.primaryColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CustomElevatedButton(
                            height: 36,
                            width: 72,
                            color: ConstColor.primaryColor,
                            buttonBorderRadius: 10,
                            horizontal: 0,
                            vertical: 0,
                            onPressed: () => controller.assignContractor(contractor),
                            child: CustomText(
                              title: ConstString.assign,
                              textSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              textColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).toList(),
              ),
      ],
    );
  }

  Widget _buildAssignedContractorCard(ContractorModel contractor, String? visitLabel) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                CustomText(
                  title: contractor.name,
                  textSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 3.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.build_outlined,
                        size: 10.sp,
                        color: ConstColor.primaryColor,
                      ),
                      SizedBox(width: 3.w),
                      CustomText(
                        title: contractor.roleLabel,
                        textSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                    ],
                  ),
                ),
                if (visitLabel != null) ...[
                  SizedBox(height: 4.h),
                  CustomText(
                    title: visitLabel,
                    textSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    textColor: ConstColor.bodyColor,
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 18.sp,
                  color: ConstColor.primaryColor,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  Icons.phone_outlined,
                  size: 18.sp,
                  color: ConstColor.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressStepperWidget extends StatelessWidget {
  const _ProgressStepperWidget({
    required this.currentIndex,
    this.reportedAgo,
    this.contractorName,
  });

  final int currentIndex;
  final String? reportedAgo;
  final String? contractorName;

  static const _labels = ['Reported', 'Assigned', 'In progress', 'Done'];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_labels.length, (index) {
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isActive = index <= currentIndex;
        final isLast = index == _labels.length - 1;

        String? subtext;
        if (index == 0 && reportedAgo != null) {
          subtext = reportedAgo;
        } else if (index == 1 && contractorName != null && currentIndex >= 1) {
          subtext = contractorName;
        }

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 18.r,
                    height: 18.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? ConstColor.primaryColor : Colors.white,
                      border: Border.all(
                        color: isActive ? ConstColor.primaryColor : const Color(0xFFE2E8F0),
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? Icon(Icons.check, size: 10.sp, color: Colors.white)
                        : (isCurrent
                            ? Center(
                                child: Container(
                                  width: 6.r,
                                  height: 6.r,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        height: 2.h,
                        color: index < currentIndex
                            ? ConstColor.primaryColor
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.h),
              CustomText(
                title: _labels[index],
                textSize: 11.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                textColor: isActive ? ConstColor.titleColor : ConstColor.bodyColor,
                textAlign: TextAlign.center,
              ),
              if (subtext != null) ...[
                SizedBox(height: 2.h),
                CustomText(
                  title: subtext,
                  textSize: 9.sp,
                  fontWeight: FontWeight.w400,
                  textColor: index == 1 ? ConstColor.primaryColor : ConstColor.bodyColor,
                  textAlign: TextAlign.center,
                  maxLine: 1,
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}
