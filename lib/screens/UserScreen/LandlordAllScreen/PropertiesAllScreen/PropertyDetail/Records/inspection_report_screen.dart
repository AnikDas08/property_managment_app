// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/inspection_report_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/inspections_controller.dart';
import 'model/inspection_model.dart';

class InspectionReportScreen extends StatelessWidget {
  const InspectionReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InspectionsController());
    return Obx(() {
      final r = controller.selectedReport.value;
      if (r == null) return const Scaffold(body: SizedBox.shrink());
      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: 'Inspection Report',
          actions: [
            IconButton(
              onPressed: controller.isDeleting.value ? null : controller.confirmDeleteReport,
              icon: Icon(Icons.delete_outline_rounded, color: ConstColor.errorColor, size: 22.sp),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            // ── Header ──
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (r.dateLabel.isNotEmpty)
                    CustomText(
                      title: r.dateLabel.toUpperCase(),
                      textSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.bodyColor,
                      letterSpacing: 0.4,
                    ),
                  CustomText(
                    title: r.areaLabel,
                    textSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  if (r.addressLabel != null)
                    CustomText(
                      title: r.addressLabel!,
                      textSize: 12.sp,
                      textColor: ConstColor.bodyColor,
                      maxLine: 2,
                    ),
                  if (r.inspectorName != null) ...[
                    SizedBox(height: 4.h),
                    CustomText(
                      title: 'Inspected by ${r.inspectorName}',
                      textSize: 11.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                  if (r.inspectorNotes != null) ...[
                    SizedBox(height: 12.h),
                    CustomText(
                      title: 'INSPECTOR NOTES',
                      textSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.bodyColor,
                      letterSpacing: 0.4,
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      title: r.inspectorNotes!,
                      textSize: 13.sp,
                      textColor: ConstColor.titleColor,
                      maxLine: 8,
                    ),
                  ],
                ],
              ),
            ),

            // ── Room checklist ──
            if (r.checklist.isNotEmpty) ...[
              SizedBox(height: 14.h),
              CustomText(
                title: 'Room Checklist (${r.checklist.length})',
                textSize: 13.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < r.checklist.length; i++)
                      _ChecklistRow(item: r.checklist[i], showDivider: i > 0),
                  ],
                ),
              ),
            ],

            // ── Photos ──
            if (r.photoUrls.isNotEmpty) ...[
              SizedBox(height: 14.h),
              CustomText(
                title: 'Inspection Photos (${r.photoUrls.length})',
                textSize: 13.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 8.h),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  childAspectRatio: 1.3,
                ),
                itemCount: r.photoUrls.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => FullScreenImageViewer.show(
                    r.photoUrls[index],
                    title: 'Inspection Photos',
                    gallery: r.photoUrls,
                    initialIndex: index,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20.r),
                    child: AppImage(
                      path: r.photoUrls[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.item, required this.showDivider});

  final RoomChecklistItemModel item;
  final bool showDivider;

  Color get _statusColor => switch (item.status) {
        RoomCheckStatus.defect => ConstColor.errorColor,
        RoomCheckStatus.fair => ConstColor.contractorIconColor,
        _ => ConstColor.tenantIconColor,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        border: showDivider ? Border(top: BorderSide(color: ConstColor.dividerColor)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(item.icon, size: 18.sp, color: ConstColor.bodyColor),
              SizedBox(width: 8.w),
              Expanded(
                child: CustomText(
                  title: item.roomName,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.titleColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _statusColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: CustomText(
                  title: item.status.label,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  textColor: _statusColor,
                ),
              ),
            ],
          ),
          if (item.status == RoomCheckStatus.defect &&
              (item.defectNotes.isNotEmpty || item.repairLogged)) ...[
            SizedBox(height: 6.h),
            Padding(
              padding: EdgeInsets.only(left: 26.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.defectNotes.isNotEmpty)
                    CustomText(
                      title: item.defectNotes,
                      textSize: 12.sp,
                      textColor: ConstColor.bodyColor,
                      maxLine: 4,
                    ),
                  if (item.repairLogged)
                    CustomText(
                      title: '✓ Repair logged',
                      textSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.tenantIconColor,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
