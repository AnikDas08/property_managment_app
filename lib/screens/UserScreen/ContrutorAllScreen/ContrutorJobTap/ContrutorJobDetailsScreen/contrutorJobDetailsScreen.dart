import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import '../ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'controller/contrutorJobDetailsController.dart';

class ContrutorJobDetailsScreen extends GetView<ContrutorJobDetailsController> {
  const ContrutorJobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ContrutorJobDetailsController>()) {
      Get.put(ContrutorJobDetailsController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.jobDetails,
        showBack: true,
      ),
      body: RefreshIndicator(
        onRefresh: controller.getJobDetails,
        color: ConstColor.primaryColor,
        backgroundColor: Colors.white,
        child: Obx(() {
          final job = controller.job.value;
  
          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
            children: [
            //=========Main Job Information Card=========//
            _buildMainInfoCard(job),
            SizedBox(height: 16.h),

            //=========Progress Stepper Card=========//
            _buildProgressCard(job),
            SizedBox(height: 20.h),

            //=========Bottom Action Buttons=========//
            _buildActionButtons(job),
          ],
        );
      }),
    ),);
  }

  Widget _buildMainInfoCard(ContractorJobModel job) {
    Color statusBg;
    Color statusTextColor;
    String statusText;

    switch (job.status) {
      case ContractorJobStatus.pending:
      case ContractorJobStatus.waitingApproval:
      case ContractorJobStatus.rejected:
        statusBg = const Color(0xFFFEF3C7);
        statusTextColor = const Color(0xFFD97706);
        statusText = ConstString.pending.toUpperCase();
        if (job.status == ContractorJobStatus.waitingApproval) {
            statusText = "WAITING APPROVAL";
        } else if (job.status == ContractorJobStatus.rejected) {
            statusText = "REJECTED";
            statusBg = const Color(0xFFFEE2E2);
            statusTextColor = ConstColor.errorColor;
        }
        break;
      case ContractorJobStatus.scheduled:
        statusBg = const Color(0xFFDBEAFE);
        statusTextColor = ConstColor.primaryColor;
        statusText = ConstString.scheduled.toUpperCase();
        break;
      case ContractorJobStatus.inProgress:
        statusBg = const Color(0xFFDBEAFE);
        statusTextColor = ConstColor.primaryColor;
        statusText = ConstString.inProgress.toUpperCase();
        break;
      case ContractorJobStatus.completed:
        statusBg = const Color(0xFFDCFCE7);
        statusTextColor = const Color(0xFF16A34A);
        statusText = ConstString.completed.toUpperCase();
        break;
      case ContractorJobStatus.cancelled:
        statusBg = const Color(0xFFFEE2E2);
        statusTextColor = ConstColor.errorColor;
        statusText = "CANCELLED";
        break;
    }

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Tags Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: CustomText(
                  title: statusText,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  textColor: statusTextColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: CustomText(
                  title: job.refCode,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Title & Address
          CustomText(
            title: job.title,
            textSize: 18.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 14.sp,
                color: ConstColor.bodyColor,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: CustomText(
                  title: job.address,
                  textSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // Priority Badge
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
                  size: 13.sp,
                  color: ConstColor.errorColor,
                ),
                SizedBox(width: 4.w),
                CustomText(
                  title: job.priorityLabel,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.errorColor,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          SizedBox(height: 12.h),

          // Job Description Header & Text
          CustomText(
            title: ConstString.jobDescription,
            textSize: 12.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 4.h),
          CustomText(
            title: job.description,
            textSize: 13.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.bodyColor,
            textHeight: 1.4,
            maxLine: 10,
          ),
          SizedBox(height: 14.h),

          // Evidence Media Section
          CustomText(
            title: '${ConstString.evidenceMedia} (${job.mediaUrls.length})',
            textSize: 12.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 8.h),
          if (job.mediaUrls.isNotEmpty)
            SizedBox(
              height: 70.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: job.mediaUrls.length,
                separatorBuilder: (context, index) => SizedBox(width: 8.w),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: AppImage(
                      path: job.mediaUrls[index],
                      width: 70.w,
                      height: 70.h,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            )
          else
            CustomText(
              title: "No evidence media available",
              textSize: 12.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
            ),
          SizedBox(height: 14.h),

          // Assigned By Line
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 14.sp,
                color: ConstColor.bodyColor,
              ),
              SizedBox(width: 6.w),
              CustomText(
                title: '${ConstString.assignedByPrefix} ${job.assignedByLandlord}',
                textSize: 12.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Tenant Contact Card
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                _buildTenantAvatar(job),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        title: job.tenantName.isNotEmpty ? job.tenantName : 'Tenant',
                        textSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.titleColor,
                      ),
                      SizedBox(height: 2.h),
                      CustomText(
                        title: ConstString.tenant,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: controller.onCallTenant,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Icon(
                          Icons.phone_outlined,
                          size: 16.sp,
                          color: ConstColor.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    InkWell(
                      onTap: controller.onMessageTenant,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 16.sp,
                          color: ConstColor.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenantAvatar(ContractorJobModel job) {
    final String resolvedImg = AppApiUrl.resolveImageUrl(job.tenantProfileImage);
    final String initials = _getInitials(job.tenantName);

    if (resolvedImg.isNotEmpty) {
      return ClipOval(
        child: AppImage(
          path: resolvedImg,
          width: 40.r,
          height: 40.r,
          fit: BoxFit.cover,
        ),
      );
    }

    return CircleAvatar(
      radius: 20.r,
      backgroundColor: const Color(0xFFDBEAFE),
      child: CustomText(
        title: initials,
        textSize: 12.sp,
        fontWeight: FontWeight.w700,
        textColor: ConstColor.primaryColor,
      ),
    );
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'T';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  Widget _buildProgressCard(ContractorJobModel job) {
    int stepIndex = 0;
    switch (job.status) {
      case ContractorJobStatus.pending:
      case ContractorJobStatus.cancelled:
      case ContractorJobStatus.rejected:
        stepIndex = 0;
        break;
      case ContractorJobStatus.scheduled:
        stepIndex = 1;
        break;
      case ContractorJobStatus.inProgress:
        stepIndex = 2;
        break;
      case ContractorJobStatus.completed:
      case ContractorJobStatus.waitingApproval: // treated as step 3 (done) or 2? Let's say 3.
        stepIndex = 3;
        break;
    }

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
          _ContractorProgressStepperWidget(currentIndex: stepIndex),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ContractorJobModel job) {
    switch (job.status) {
      case ContractorJobStatus.pending:
      case ContractorJobStatus.rejected:
        return Column(
          children: [
            CustomElevatedButton(
              height: 48,
              color: ConstColor.primaryColor,
              buttonBorderRadius: 12,
              onPressed: controller.onAcceptAndScheduleVisit,
              child: CustomText(
                title: ConstString.acceptJobAndScheduleVisit,
                textSize: 14.sp,
                fontWeight: FontWeight.w600,
                textColor: Colors.white,
              ),
            ),
            SizedBox(height: 10.h),
            CustomElevatedButton(
              height: 48,
              color: ConstColor.errorColor,
              buttonBorderRadius: 12,
              onPressed: controller.onReject,
              child: CustomText(
                title: ConstString.reject,
                textSize: 14.sp,
                fontWeight: FontWeight.w600,
                textColor: Colors.white,
              ),
            ),
          ],
        );

      case ContractorJobStatus.scheduled:
        return Obx(() {
          if (controller.isStartingJob.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return CustomElevatedButton(
            height: 48,
            color: ConstColor.primaryColor,
            buttonBorderRadius: 12,
            icon: Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
            onPressed: controller.onStartJob,
            child: CustomText(
              title: ConstString.startJob,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
              textColor: Colors.white,
            ),
          );
        });

      case ContractorJobStatus.inProgress:
        return CustomElevatedButton(
          height: 48,
          color: ConstColor.primaryColor,
          buttonBorderRadius: 12,
          onPressed: controller.onFinishAndSubmitInvoice,
          child: CustomText(
            title: ConstString.finishAndSubmitInvoice,
            textSize: 14.sp,
            fontWeight: FontWeight.w600,
            textColor: Colors.white,
          ),
        );

      case ContractorJobStatus.waitingApproval:
      case ContractorJobStatus.completed:
        return CustomElevatedButton(
          height: 48,
          color: const Color(0xFFEFF6FF),
          buttonBorderRadius: 12,
          onPressed: controller.onJobCompletedTap,
          child: CustomText(
            title: ConstString.jobCompleted,
            textSize: 14.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.primaryColor,
          ),
        );
      case ContractorJobStatus.cancelled:
        return CustomElevatedButton(
          height: 48,
          color: const Color(0xFFEFF6FF),
          buttonBorderRadius: 12,
          onPressed: (){},
          child: CustomText(
            title: "Job Cancelled",
            textSize: 14.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.primaryColor,
          ),
        );
    }
  }
}

class _ContractorProgressStepperWidget extends StatelessWidget {
  const _ContractorProgressStepperWidget({required this.currentIndex});

  final int currentIndex;
  static const _labels = ['Pending', 'Scheduled', 'In progress', 'Done'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length, (index) {
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isActive = index <= currentIndex;
        final isLast = index == _labels.length - 1;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? ConstColor.primaryColor : Colors.white,
                      border: Border.all(
                        color: isActive ? ConstColor.primaryColor : const Color(0xFFE2E8F0),
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? Icon(Icons.check, size: 12.sp, color: Colors.white)
                        : (isCurrent
                            ? Center(
                                child: Container(
                                  width: 8.r,
                                  height: 8.r,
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
            ],
          ),
        );
      }),
    );
  }
}
