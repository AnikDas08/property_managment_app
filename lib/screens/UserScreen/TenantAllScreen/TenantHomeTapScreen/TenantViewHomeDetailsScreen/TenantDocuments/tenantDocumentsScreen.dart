import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantDocumentsContrller.dart';

class TenantDocumentScreen extends GetView<TenantDocumentController> {
  const TenantDocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantDocumentController>()) {
      Get.put(TenantDocumentController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.documents,
        showBack: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            //=========Search Bar=========//
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              child: CustomTextFormField(
                textController: controller.searchController,
                hintText: CustomText(
                  title: ConstString.searchDocumentsHint,
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
                backgroundColor: Colors.white,
                borderRadius: 12,
              ),
            ),

            //=========Documents List=========//
            Expanded(
              child: Obx(
                () {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final documents = controller.filteredDocuments;

                  if (documents.isEmpty) {
                    return Center(
                      child: CustomText(
                        title: ConstString.noRecordsYet,
                        textSize: 14.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 24.h),
                    itemCount: documents.length,
                    separatorBuilder: (context, index) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final doc = documents[index];
                      return _TenantDocumentTile(
                        doc: doc,
                        onTap: () => controller.onDocumentTap(doc),
                      );
                    },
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

class _TenantDocumentTile extends StatelessWidget {
  const _TenantDocumentTile({
    required this.doc,
    required this.onTap,
  });

  final TenantDocumentItemModel doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPdf = doc.isPdf;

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
            if (doc.isImage)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: AppImage(
                  url: doc.url,
                  width: 44.r,
                  height: 44.r,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: isPdf ? const Color(0xFFFEF2F2) : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  isPdf ? Icons.picture_as_pdf_rounded : Icons.description_outlined,
                  color: isPdf ? const Color(0xFFEF4444) : ConstColor.primaryColor,
                  size: 22.sp,
                ),
              ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: doc.title,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                  SizedBox(height: 3.h),
                  CustomText(
                    title: doc.fileTypeLabel,
                    textSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: ConstColor.bodyColor,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}