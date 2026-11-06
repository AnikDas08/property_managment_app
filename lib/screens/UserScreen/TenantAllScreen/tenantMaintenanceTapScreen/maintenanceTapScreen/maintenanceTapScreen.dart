import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/mantenanceTapController.dart';

class MaintenanceTapScreen extends GetView<MantenanceTapController> {
  const MaintenanceTapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MantenanceTapController>()) {
      Get.put(MantenanceTapController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => await controller.fetchMaintenanceIssues(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                child: CustomText(
                  title: 'Maintenance',
                  textSize: 22.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
              ),
              Expanded(
                child: Obx(
                  () => controller.isLoading.value
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(height: 200.h),
                            const Center(child: CircularProgressIndicator()),
                          ],
                        )
                      : controller.issues.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(height: 200.h),
                                Center(
                                  child: CustomText(
                                    title: "No maintenance issues found",
                                    textSize: 14.sp,
                                    textColor: ConstColor.bodyColor,
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                              itemCount: controller.issues.length,
                              separatorBuilder: (context, index) => SizedBox(height: 12.h),
                              itemBuilder: (context, index) {
                                final issue = controller.issues[index];
                                return _MaintenanceIssueTile(
                                  issue: issue,
                                  onTap: () => controller.onIssueTap(issue),
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MaintenanceIssueTile extends StatelessWidget {
  const _MaintenanceIssueTile({
    required this.issue,
    required this.onTap,
  });

  final MaintenanceIssueModel issue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AppImage(
                path: (issue.tenantImage != null && issue.tenantImage!.isNotEmpty)
                    ? issue.tenantImage
                    : (issue.photoUrls.isNotEmpty
                        ? issue.photoUrls.first
                        : 'assets/images/home_screen_property.png'),
                name: issue.tenantName,
                width: 60.r,
                height: 60.r,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomText(
                          title: issue.title,
                          textSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                          maxLine: 1,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      CustomText(
                        title: issue.reportedAgoLabel,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  CustomText(
                    title: '${issue.propertyName} · ${issue.unitLabel}',
                    textSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      if (issue.status == IssueStatus.inProgress) ...[
                        _buildBadge(
                          label: 'In progress',
                          bgColor: const Color(0xFFDBEAFE),
                          textColor: ConstColor.primaryColor,
                        ),
                        SizedBox(width: 6.w),
                      ],
                      if (issue.priority == IssuePriority.urgent)
                        _buildBadge(
                          label: 'Urgent',
                          bgColor: const Color(0xFFFEF3C7),
                          textColor: const Color(0xFFD97706),
                        )
                      else if (issue.priority == IssuePriority.low)
                        _buildBadge(
                          label: 'Low',
                          bgColor: const Color(0xFFDCFCE7),
                          textColor: const Color(0xFF16A34A),
                        ),
                      const Spacer(),
                      if (issue.status == IssueStatus.open)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: CustomText(
                            title: 'Assign',
                            textSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: CustomText(
        title: label,
        textSize: 11.sp,
        fontWeight: FontWeight.w600,
        textColor: textColor,
      ),
    );
  }
}
