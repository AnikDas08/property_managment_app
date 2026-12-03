// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/certificate_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../utils/date_input_formatter.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/records_controller.dart';
import 'model/records_model.dart';

class CertificateListScreen extends StatelessWidget {
  const CertificateListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RecordsController>(tag: 'records');
    return Obx(() {
      final type = controller.selectedComplianceType.value;
      if (type == null) return const Scaffold(body: SizedBox.shrink());
      final current = controller.currentCertFor(type);
      final history = controller.historyFor(type);

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: type.screenTitle,
          actions: [
            Center(
              child: Obx(() {
                if (controller.isUploadingCompliance.value ||
                    controller.isDeletingCompliance.value) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ConstColor.primaryColor,
                      ),
                    ),
                  );
                }
                return GestureDetector(
                  onTap: () => controller.pickAndUploadCertificate(type),
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 12.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: ConstColor.primaryColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.upload_rounded,
                            size: 15.sp, color: Colors.white),
                        SizedBox(width: 4.w),
                        CustomText(
                          title: ConstString.upload,
                          textSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Obx(() {
                if (controller.isUploadingCompliance.value ||
                    controller.isDeletingCompliance.value) {
                  return const LinearProgressIndicator(
                    color: ConstColor.primaryColor,
                    backgroundColor: ConstColor.infoBg,
                  );
                }
                return const SizedBox.shrink();
              }),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingCompliance.value &&
                      controller.certsFor(type).isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            color: ConstColor.primaryColor,
                          ),
                          SizedBox(height: 12.h),
                          CustomText(
                            title: 'Loading compliance certificates...',
                            textSize: 13.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => controller.fetchComplianceByType(type),
                    color: ConstColor.primaryColor,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(16.r),
                      children: [
                        if (controller.certsFor(type).isEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                    color:
                                        ConstColor.titleColor.withAlpha(30))),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  size: 36.sp,
                                  color: ConstColor.bodyColor,
                                ),
                                SizedBox(height: 10.h),
                                CustomText(
                                  title: ConstString.noFilesUploaded,
                                  textSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.titleColor,
                                ),
                                SizedBox(height: 4.h),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 24.w),
                                  child: CustomText(
                                    title:
                                        'Upload document for ${type.label}.',
                                    textSize: 12.sp,
                                    textColor: ConstColor.bodyColor,
                                    textAlign: TextAlign.center,
                                    maxLine: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),
                          CustomElevatedButton(
                            onPressed: () =>
                                controller.pickAndUploadCertificate(type),
                            icon: Icon(
                              Icons.upload_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            child: CustomText(
                              title: ConstString.uploadCertificate,
                              textColor: Colors.white,
                              textSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else ...[
                          if (current != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CustomText(
                                  title: ConstString.currentCertificate,
                                  textSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.bodyColor,
                                  letterSpacing: 0.5,
                                ),
                                if (type != ComplianceType.otherDocuments)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CustomText(
                                        title: 'Smart Reminder',
                                        textSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                        textColor: current.smartReminderEnabled
                                            ? ConstColor.primaryColor
                                            : ConstColor.bodyColor,
                                      ),
                                      SizedBox(width: 2.w),
                                      Transform.scale(
                                        scale: 0.78,
                                        child: Switch.adaptive(
                                          value: current.smartReminderEnabled,
                                          activeTrackColor:
                                              ConstColor.primaryColor,
                                          onChanged: (val) => controller
                                              .toggleCurrentCertReminder(
                                                  type, current, val),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            if (type != ComplianceType.otherDocuments &&
                                current.smartReminderEnabled) ...[
                              SizedBox(height: 8.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 10.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                      color: ConstColor.primaryColor
                                          .withAlpha(50)),
                                ),
                                child: Builder(
                                  builder: (context) {
                                    final rawExpiry =
                                        current.expiryDateLabel?.trim();
                                    final hasExpiry = rawExpiry != null &&
                                        rawExpiry.isNotEmpty;
                                    final now = DateTime.now();
                                    final fallbackExp = DateTime(
                                        now.year + 1, now.month, now.day);
                                    final displayExpiry = hasExpiry
                                        ? rawExpiry
                                        : DateInputFormatter.formatDisplay(
                                            fallbackExp);
                                    final exp = hasExpiry
                                        ? (DateInputFormatter.tryParse(
                                                rawExpiry) ??
                                            fallbackExp)
                                        : fallbackExp;
                                    final rem = DateTime(
                                        exp.year, exp.month - 1, exp.day);
                                    return Row(
                                      children: [
                                        Icon(
                                          Icons.event_available_rounded,
                                          size: 18.sp,
                                          color: ConstColor.primaryColor,
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                title:
                                                    'Certificate Expiry Date',
                                                textSize: 11.sp,
                                                fontWeight: FontWeight.w500,
                                                textColor: ConstColor.bodyColor,
                                              ),
                                              SizedBox(height: 2.h),
                                              CustomText(
                                                title: displayExpiry,
                                                textSize: 13.sp,
                                                fontWeight: FontWeight.w600,
                                                textColor:
                                                    ConstColor.titleColor,
                                              ),
                                              SizedBox(height: 2.h),
                                              CustomText(
                                                title:
                                                    'Reminder: 1 month before (${DateInputFormatter.formatDisplay(rem)})',
                                                textSize: 11.sp,
                                                fontWeight: FontWeight.w500,
                                                textColor:
                                                    ConstColor.primaryColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                            SizedBox(height: 8.h),
                            _CertTile(
                              cert: current,
                              type: type,
                              controller: controller,
                            ),
                          ],
                          if (history.isNotEmpty) ...[
                            SizedBox(height: current != null ? 16.h : 0),
                            CustomText(
                              title:
                                  '${ConstString.historyLabel} (${history.length})',
                              textSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.bodyColor,
                              letterSpacing: 0.5,
                            ),
                            SizedBox(height: 8.h),
                            ...history.map(
                              (c) => Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: _CertTile(
                                  cert: c,
                                  type: type,
                                  controller: controller,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _CertTile extends StatelessWidget {
  const _CertTile({
    required this.cert,
    required this.type,
    required this.controller,
  });

  final CertificateFileModel cert;
  final ComplianceType type;
  final RecordsController controller;

  @override
  Widget build(BuildContext context) {
    final lower = (cert.fileUrl ?? cert.fileName).toLowerCase();
    final isImage = lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp');

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => controller.openDocument(cert),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Row(
              children: [
                CustomIconBadge(
                  icon: isImage ? Icons.image_outlined : type.icon,
                  iconColor: type.iconColor,
                  backgroundColor: type.iconColor.withAlpha(30),
                  size: 38,
                  isCircle: false,
                  borderRadius: 10,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: cert.fileName,
                        textSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                        maxLine: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          Flexible(
                            child: CustomText(
                              title: '${cert.sizeLabel} · ${cert.dateLabel}',
                              textSize: 11.sp,
                              textColor: ConstColor.bodyColor,
                              maxLine: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (cert.isCurrent) ...[
                            SizedBox(width: 6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 1.h,
                              ),
                              decoration: BoxDecoration(
                                color: ConstColor.infoBg,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: CustomText(
                                title: ConstString.current,
                                textSize: 9.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.primaryColor,
                                maxLine: 1,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (cert.expiryDateLabel != null &&
                          cert.expiryDateLabel!.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              cert.smartReminderEnabled
                                  ? Icons.alarm_on_outlined
                                  : Icons.event_outlined,
                              size: 12.sp,
                              color: ConstColor.primaryColor,
                            ),
                            SizedBox(width: 4.w),
                            CustomText(
                              title: 'Exp: ${cert.expiryDateLabel}',
                              textSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              textColor: ConstColor.primaryColor,
                              maxLine: 1,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 4.w),
                IconButton(
                  tooltip: 'Edit',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.all(6.r),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19.sp,
                    color: ConstColor.titleColor,
                  ),
                  onPressed: () =>
                      controller.editCertificateDetails(type, cert),
                ),
                SizedBox(width: 2.w),
                IconButton(
                  tooltip: 'Download',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.all(6.r),
                  icon: Icon(
                    Icons.download_rounded,
                    size: 20.sp,
                    color: ConstColor.primaryColor,
                  ),
                  onPressed: () => controller.downloadDocument(cert),
                ),
                SizedBox(width: 4.w),
                IconButton(
                  tooltip: 'Delete',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.all(6.r),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20.sp,
                    color: ConstColor.errorColor,
                  ),
                  onPressed: () =>
                      controller.confirmDeleteCertificate(type, cert),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
