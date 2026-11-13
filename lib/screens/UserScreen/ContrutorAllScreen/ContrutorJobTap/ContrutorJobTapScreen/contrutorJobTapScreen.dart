import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/contrutorJobTapController.dart';

class ContrutorJobTapScreen extends GetView<ContrutorJobTapController> {
  const ContrutorJobTapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ContrutorJobTapController>()) {
      Get.put(ContrutorJobTapController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //=========Screen Title=========//
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
              child: CustomText(
                title: ConstString.jobs,
                textSize: 22.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
            ),

            //=========Search & Filter Row=========//
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      textController: controller.searchController,
                      hintText: CustomText(
                        title: ConstString.searchJobsHint,
                        textSize: 13.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20.sp,
                        color: ConstColor.bodyColor,
                      ),
                      backgroundColor: Colors.white,
                      borderRadius: 12,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Obx(
                    () => Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: ConstColor.dividerColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedStatusFilter.value,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20.sp,
                            color: ConstColor.bodyColor,
                          ),
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          items: controller.statusFilterOptions.map((status) {
                            return DropdownMenuItem<String>(
                              value: status,
                              child: CustomText(
                                title: status,
                                textSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.titleColor,
                              ),
                            );
                          }).toList(),
                          onChanged: controller.onStatusFilterChanged,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            //=========Jobs List=========//
            Expanded(
              child: Obx(
                () {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final jobs = controller.filteredJobs;

                  if (jobs.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchJobs,
                      color: ConstColor.primaryColor,
                      backgroundColor: Colors.white,
                      child: ListView(
                        children: [
                          SizedBox(height: 100.h),
                          Center(
                            child: CustomText(
                              title: ConstString.noRecordsYet,
                              textSize: 14.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.fetchJobs,
                    color: ConstColor.primaryColor,
                    backgroundColor: Colors.white,
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                      itemCount: jobs.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final job = jobs[index];
                        return _ContractorJobCardTile(
                          job: job,
                          onTap: () => controller.onJobTap(job),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractorJobCardTile extends StatelessWidget {
  const _ContractorJobCardTile({
    required this.job,
    required this.onTap,
  });

  final ContractorJobModel job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color statusBg;
    Color statusTextColor;
    String statusText;

    switch (job.status) {
      case ContractorJobStatus.pending:
      case ContractorJobStatus.waitingApproval:
      case ContractorJobStatus.rejected:
        statusBg = const Color(0xFFFEF3C7);
        statusTextColor = const Color(0xFFD97706);
        statusText = ConstString.pending;
        if (job.status == ContractorJobStatus.waitingApproval) {
            statusText = "Waiting Approval";
        } else if (job.status == ContractorJobStatus.rejected) {
            statusText = "Rejected";
            statusBg = const Color(0xFFFEE2E2);
            statusTextColor = ConstColor.errorColor;
        }
        break;
      case ContractorJobStatus.scheduled:
        statusBg = const Color(0xFFDBEAFE);
        statusTextColor = ConstColor.primaryColor;
        statusText = ConstString.scheduled;
        break;
      case ContractorJobStatus.inProgress:
        statusBg = const Color(0xFFDBEAFE);
        statusTextColor = ConstColor.primaryColor;
        statusText = ConstString.inProgress;
        break;
      case ContractorJobStatus.completed:
        statusBg = const Color(0xFFDCFCE7);
        statusTextColor = const Color(0xFF16A34A);
        statusText = ConstString.completed;
        break;
      case ContractorJobStatus.cancelled:
        statusBg = const Color(0xFFFEE2E2);
        statusTextColor = ConstColor.errorColor;
        statusText = "Cancelled";
        break;
    }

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
              color: Colors.black.withAlpha(6),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AppImage(
                path: job.mediaUrls.isNotEmpty
                    ? job.mediaUrls.first
                    : 'assets/images/home_screen_property.png',
                width: 54.r,
                height: 54.r,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: job.title,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 12.sp,
                        color: ConstColor.bodyColor,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: CustomText(
                          title: job.address,
                          textSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                          maxLine: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12.sp,
                        color: ConstColor.bodyColor,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: job.dateTimeLabel,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: CustomText(
                title: statusText,
                textSize: 10.sp,
                fontWeight: FontWeight.w600,
                textColor: statusTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
