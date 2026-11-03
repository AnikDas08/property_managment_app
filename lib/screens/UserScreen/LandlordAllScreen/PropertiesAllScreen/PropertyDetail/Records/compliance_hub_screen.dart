import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../widget/action_sheet.dart';
import '../widget/nav_list_tile.dart';
import 'controller/records_controller.dart';
import 'model/records_model.dart';

class ComplianceHubScreen extends StatelessWidget {
  const ComplianceHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RecordsController>(tag: 'records');
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.compliance,
        actions: [
          Center(
            child: Obx(() {
              if (controller.isUploadingCompliance.value) {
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
                onTap: () => _showUploadPicker(controller),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 12.w),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.upload_rounded,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: ConstString.upload,
                        textSize: 13.sp,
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
              if (controller.isUploadingCompliance.value) {
                return const LinearProgressIndicator(
                  color: ConstColor.primaryColor,
                  backgroundColor: ConstColor.infoBg,
                );
              }
              return const SizedBox.shrink();
            }),
            Expanded(
              child: Obx(
                () => ListView(
                  padding: EdgeInsets.all(16.r),
                  children: ComplianceType.values.map((type) {
                    final certs = controller.certsFor(type);
                    final current = controller.currentCertFor(type);
                    String subtitle = 'No document uploaded';
                    if (current != null) {
                      subtitle = 'Current: ${current.fileName}';
                    } else if (certs.isNotEmpty) {
                      subtitle = '${certs.length} document(s) uploaded';
                    }

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: NavListTile(
                        icon: type.icon,
                        iconColor: type.iconColor,
                        iconBg: type.iconColor.withAlpha(30),
                        title: type.label,
                        subtitle: subtitle,
                        onTap: () => controller.openCertificateList(type),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadPicker(RecordsController controller) {
    CustomActionSheet.show(
      ComplianceType.values
          .map((type) => ActionSheetItem(
                label: type.label,
                icon: type.icon,
                color: type.iconColor,
                iconBg: type.iconColor.withAlpha(25),
                onTap: () => controller.pickAndUploadCertificate(type),
              ))
          .toList(),
      title: ConstString.uploadDocumentTitle,
    );
  }
}
