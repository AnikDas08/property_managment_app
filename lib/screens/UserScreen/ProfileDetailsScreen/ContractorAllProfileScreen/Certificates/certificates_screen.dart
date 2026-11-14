import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'Controller/certificates_controller.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CertificatesController>(
      init: CertificatesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: GlobalAppBar(
            title: "Certificates",
            showBack: true,
            actions: [
              TextButton.icon(
                onPressed: controller.showAddCertificateDialog,
                icon: Icon(Icons.add, color: ConstColor.primaryColor, size: 18.sp),
                label: CustomText(
                  title: "Add Certificate",
                  textColor: ConstColor.primaryColor,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 8.w),
            ],
          ),
          body: SafeArea(
            child: Obx(
              () {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.certificates.isEmpty) {
                  return Center(
                    child: CustomText(
                      title: "No certificates found",
                      textSize: 14.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                  itemCount: controller.certificates.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final item = controller.certificates[index];
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: ConstColor.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: item.certificateName,
                            textSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: ConstColor.primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.attach_file_rounded, color: ConstColor.primaryColor, size: 14.sp),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: CustomText(
                                          title: item.fileName,
                                          textSize: 12.sp,
                                          textColor: ConstColor.primaryColor,
                                          fontWeight: FontWeight.w500,
                                          maxLine: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              GestureDetector(
                                onTap: () => controller.viewCertificate(item),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: ConstColor.dividerColor),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.remove_red_eye_outlined, color: ConstColor.primaryColor, size: 16.sp),
                                      SizedBox(width: 4.w),
                                      CustomText(
                                        title: "View",
                                        textSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                        textColor: ConstColor.primaryColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: () => controller.deleteCertificate(item),
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: ConstColor.dividerColor),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.delete_outline_rounded, color: ConstColor.bodyColor, size: 18.sp),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}