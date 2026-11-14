// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/maintenance_issue_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/widget/CustomStatusChip/custom_status_chip.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/maintenance_controller.dart';
import 'model/maintenance_issue_model.dart';
import 'widget/contractor_tile.dart';

class MaintenanceIssueDetailScreen extends GetView<MaintenanceController> {
  const MaintenanceIssueDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final data = controller.selectedIssue.value;
      if (data == null) return const SizedBox.shrink();

      final isAssigned = data.assignedContractor != null ||
          data.status == IssueStatus.assigned ||
          data.status == IssueStatus.inProgress ||
          data.status == IssueStatus.done;
      final showAssignList = !isAssigned;

      final location = [
        if (data.propertyName.isNotEmpty) data.propertyName,
        if (data.unitLabel.isNotEmpty) data.unitLabel,
      ].join(', ');

      final thumb = data.photoUrls.isNotEmpty ? data.photoUrls.first : null;

      // Top chips: only priority + contractor assign / not assign
      final assignChipLabel =
          isAssigned ? 'Assigned' : 'Needs contractor';
      final assignChipColor =
          isAssigned ? ConstColor.primaryColor : ConstColor.purpleColor;
      final assignChipBg =
          isAssigned ? ConstColor.infoBg : ConstColor.purpleBg;

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: ConstString.maintenanceIssue),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              ListView(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
          children: [
            // Priority + contractor assign status only
            Row(
              children: [
                CustomStatusChip(
                  label: '${data.priority.label} priority',
                  color: data.priority.color,
                  backgroundColor: data.priority.bg,
                  icon: data.priority == IssuePriority.urgent ||
                          data.priority == IssuePriority.high
                      ? Icons.schedule_rounded
                      : Icons.warning_amber_rounded,
                ),
                SizedBox(width: 8.w),
                CustomStatusChip(
                  label: assignChipLabel,
                  color: assignChipColor,
                  backgroundColor: assignChipBg,
                ),
              ],
            ),
            SizedBox(height: 12.h),

            // Property / tenant card
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: thumb != null
                        ? AppImage(
                            path: thumb,
                            width: 56.r,
                            height: 56.r,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 56.r,
                            height: 56.r,
                            color: ConstColor.dividerColor,
                            child: Icon(
                              Icons.apartment_rounded,
                              color: ConstColor.bodyColor,
                              size: 22.sp,
                            ),
                          ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          text: location.isNotEmpty ? location : data.refCode,
                        ),
                        SizedBox(height: 4.h),
                        _InfoRow(
                          icon: Icons.person_outline_rounded,
                          text: data.tenantName.isNotEmpty
                              ? data.tenantName
                              : '—',
                        ),
                        SizedBox(height: 4.h),
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          text: data.tenantPhone.isNotEmpty
                              ? data.tenantPhone
                              : '—',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // Issue details card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: data.issueType.bg,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: CustomText(
                      title: data.issueType.label,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      textColor: data.issueType.color,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: ConstColor.infoBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.build_rounded,
                          size: 18.sp,
                          color: ConstColor.primaryColor,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: data.title,
                              textSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                              maxLine: 3,
                            ),
                            SizedBox(height: 2.h),
                            CustomText(
                              title:
                                  'Reported ${data.reportedAgoLabel} · ${data.refCode}',
                              textSize: 11.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  CustomText(
                    title: data.description,
                    textSize: 13.sp,
                    textColor: ConstColor.titleColor,
                    maxLine: 12,
                    textHeight: 1.45,
                  ),
                  if (data.photoUrls.isNotEmpty ||
                      data.videoUrls.isNotEmpty) ...[
                    SizedBox(height: 14.h),
                    CustomText(
                      title:
                          'Photos (${data.photoUrls.length}${data.videoUrls.isNotEmpty ? ' · ${data.videoUrls.length} video' : ''})',
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.titleColor,
                    ),
                    SizedBox(height: 8.h),
                    _MediaThumbnails(
                      photoUrls: data.photoUrls,
                      videoUrls: data.videoUrls,
                    ),
                  ],
                  if (data.tenantPays) ...[
                    SizedBox(height: 10.h),
                    CustomText(
                      title: ConstString.tenantPays,
                      textSize: 11.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // Progress
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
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
                  _ProgressStepper(currentIndex: data.status.stepIndex),
                ],
              ),
            ),
            SizedBox(height: 14.h),

            // Unassigned → assign list (image 1)
            if (showAssignList) ...[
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
                    onTap: controller.openAssignContractor,
                    child: CustomText(
                      title: ConstString.viewAll,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.primaryColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              CustomText(
                title:
                    '${ConstString.suggestedForPrefix} ${data.issueType.label}',
                textSize: 11.sp,
                textColor: ConstColor.bodyColor,
              ),
              SizedBox(height: 10.h),
              if (controller.isLoadingSuggested.value &&
                  controller.suggestedContractors.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: ConstColor.primaryColor,
                    ),
                  ),
                )
              else if (controller.suggestedContractors.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: CustomText(
                    title: 'No suggested contractors',
                    textSize: 12.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                )
              else
                ...controller.suggestedContractors.take(3).map(
                      (c) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: ContractorTile(
                          data: c,
                          onTap: () => controller.openContractorDetail(c),
                          trailing: SizedBox(
                            height: 32.h,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: ConstColor.primaryColor,
                                padding:
                                    EdgeInsets.symmetric(horizontal: 16.w),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              onPressed: () =>
                                  controller.assignContractor(c),
                              child: CustomText(
                                title: ConstString.assign,
                                textColor: Colors.white,
                                textSize: 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ],

            // Assigned → contractor card (image 2)
            if (isAssigned && data.assignedContractor != null)
              ContractorTile(
                data: data.assignedContractor!,
                onTap: () => controller
                    .openContractorDetail(data.assignedContractor!),
                subtitle: data.visitLabel ?? ConstString.visitNotScheduled,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SquareIconButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      onTap: controller.messageAssignedContractor,
                    ),
                    SizedBox(width: 8.w),
                    _SquareIconButton(
                      icon: Icons.call_outlined,
                      onTap: controller.callAssignedContractor,
                    ),
                  ],
                ),
              ),

            SizedBox(height: 22.h),
            Center(
              child: GestureDetector(
                onTap: controller.confirmCancelIssue,
                child: CustomText(
                  title: ConstString.cancelIssue,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.errorColor,
                ),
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
                    minHeight: 2,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: ConstColor.bodyColor),
        SizedBox(width: 4.w),
        Expanded(
          child: CustomText(
            title: text,
            textSize: 12.sp,
            textColor: ConstColor.titleColor,
            maxLine: 1,
          ),
        ),
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ConstColor.infoBg,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: 18.sp, color: ConstColor.primaryColor),
      ),
    );
  }
}

class _MediaThumbnails extends StatelessWidget {
  const _MediaThumbnails({
    required this.photoUrls,
    required this.videoUrls,
  });
  final List<String> photoUrls;
  final List<String> videoUrls;

  Future<void> _openVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      AppSnackBar.error('Invalid video url');
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) AppSnackBar.error('Could not open video');
  }

  @override
  Widget build(BuildContext context) {
    final total = photoUrls.length + videoUrls.length;
    return SizedBox(
      height: 72.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: total,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          if (index < photoUrls.length) {
            return GestureDetector(
              onTap: () => FullScreenImageViewer.show(
                photoUrls[index],
                title: 'Issue Photos',
                gallery: photoUrls,
                initialIndex: index,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: AppImage(
                  path: photoUrls[index],
                  width: 72.w,
                  height: 72.h,
                  fit: BoxFit.cover,
                ),
              ),
            );
          }
          final videoIndex = index - photoUrls.length;
          return GestureDetector(
            onTap: () => _openVideo(videoUrls[videoIndex]),
            child: Container(
              width: 72.w,
              height: 72.h,
              decoration: BoxDecoration(
                color: const Color(0xFF0F2744),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28.sp,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressStepper extends StatelessWidget {
  const _ProgressStepper({required this.currentIndex});
  final int currentIndex;
  static const _labels = ['Reported', 'Assigned', 'In progress', 'Done'];

  @override
  Widget build(BuildContext context) {
    const active = ConstColor.primaryColor;
    final inactive = const Color(0xFFE5E7EB);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_labels.length, (index) {
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isFirst = index == 0;
        final isLast = index == _labels.length - 1;

        return Expanded(
          child: Column(
            children: [
              SizedBox(
                height: 26.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Connector lines behind the dot
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2.h,
                            color: isFirst
                                ? Colors.transparent
                                : (index <= currentIndex ? active : inactive),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 2.h,
                            color: isLast
                                ? Colors.transparent
                                : (index < currentIndex ? active : inactive),
                          ),
                        ),
                      ],
                    ),
                    _ProgressDot(
                      isCompleted: isCompleted,
                      isCurrent: isCurrent,
                      active: active,
                      inactive: inactive,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                _labels[index],
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: ConstColor.titleColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot({
    required this.isCompleted,
    required this.isCurrent,
    required this.active,
    required this.inactive,
  });

  final bool isCompleted;
  final bool isCurrent;
  final Color active;
  final Color inactive;

  @override
  Widget build(BuildContext context) {
    // Current: solid blue with soft halo
    if (isCurrent) {
      return Container(
        width: 20.r,
        height: 20.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active.withAlpha(45),
        ),
        child: Container(
          width: 12.r,
          height: 12.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active,
          ),
        ),
      );
    }

    // Completed: filled blue + white check
    if (isCompleted) {
      return Container(
        width: 18.r,
        height: 18.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active,
        ),
        child: Icon(Icons.check_rounded, size: 11.sp, color: Colors.white),
      );
    }

    // Pending: empty grey outline
    return Container(
      width: 16.r,
      height: 16.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: inactive, width: 1.5),
      ),
    );
  }
}
