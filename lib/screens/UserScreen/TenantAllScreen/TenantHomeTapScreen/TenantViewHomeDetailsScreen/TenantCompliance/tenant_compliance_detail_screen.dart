import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/records_controller.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/model/records_model.dart';
import 'tenant_compliance_screen.dart';

/// Read-only certificates of one compliance type for the tenant:
/// view and download only — no upload, edit, delete or reminder switch.
class TenantComplianceDetailScreen extends StatelessWidget {
  const TenantComplianceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RecordsController controller = TenantComplianceScreen.controller;
    final type =
        controller.selectedComplianceType.value ?? ComplianceType.gasSafety;

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: type.screenTitle, showBack: true),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchComplianceByType(type),
          child: Obx(() {
            final current = controller.currentCertFor(type);
            final history = controller.historyFor(type);
            final loading = controller.isLoadingCompliance.value;

            if (loading && current == null && history.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              children: [
                _sectionLabel('CURRENT CERTIFICATE'),
                SizedBox(height: 8.h),
                if (current == null)
                  _emptyBox('No certificate uploaded yet')
                else ...[
                  if (type != ComplianceType.otherDocuments) ...[
                    _expiryBox(current),
                    SizedBox(height: 10.h),
                  ],
                  _CertTile(cert: current, type: type, controller: controller),
                ],
                SizedBox(height: 20.h),
                _sectionLabel('HISTORY'),
                SizedBox(height: 8.h),
                if (history.isEmpty)
                  _emptyBox('No previous certificates')
                else
                  ...history.map(
                    (c) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _CertTile(
                          cert: c, type: type, controller: controller),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => CustomText(
        title: text,
        textSize: 11.sp,
        fontWeight: FontWeight.w700,
        textColor: ConstColor.bodyColor,
        letterSpacing: 0.5,
      );

  Widget _emptyBox(String text) => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: CustomText(
          title: text,
          textSize: 13.sp,
          textColor: ConstColor.bodyColor,
          textAlign: TextAlign.center,
        ),
      );

  Widget _expiryBox(CertificateFileModel cert) {
    final exp = cert.expiryDateLabel;
    final hasExp = exp != null && exp.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: ConstColor.infoBg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.event_outlined,
              size: 16.sp, color: ConstColor.primaryColor),
          SizedBox(width: 8.w),
          Expanded(
            child: CustomText(
              title: hasExp
                  ? 'Certificate Expiry Date: $exp'
                  : 'Certificate Expiry Date: Not set',
              textSize: 12.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.primaryColor,
            ),
          ),
        ],
      ),
    );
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
    final lower = (cert.fileUrl ?? '').toLowerCase();
    final isImage = lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp');

    return GestureDetector(
      onTap: () => controller.openDocument(cert),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: type.iconColor.withAlpha(30),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                isImage ? Icons.image_outlined : type.icon,
                color: type.iconColor,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: cert.fileName,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                  SizedBox(height: 3.h),
                  CustomText(
                    title: '${cert.sizeLabel} · ${cert.dateLabel}',
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'View',
              onPressed: () => controller.openDocument(cert),
              icon: Icon(Icons.visibility_outlined,
                  size: 20.sp, color: ConstColor.primaryColor),
            ),
            if (!isImage)
              IconButton(
                tooltip: 'Download',
                onPressed: () => controller.downloadDocument(cert),
                icon: Icon(Icons.download_outlined,
                    size: 20.sp, color: ConstColor.bodyColor),
              ),
          ],
        ),
      ),
    );
  }
}
