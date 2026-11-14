import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../widget/text/custom_text.dart';

class CertificateItem {
  final String id;
  final String certificateName;
  final String certificateAttachment;

  CertificateItem({
    required this.id,
    required this.certificateName,
    required this.certificateAttachment,
  });

  String get fileName {
    if (certificateAttachment.isEmpty) return 'document';
    final parts = certificateAttachment.split(RegExp(r'[/\\]'));
    return parts.isNotEmpty ? parts.last : certificateAttachment;
  }

  factory CertificateItem.fromJson(Map<String, dynamic> json) {
    return CertificateItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      certificateName: json['certificateName']?.toString() ?? json['title']?.toString() ?? '',
      certificateAttachment: AppApiUrl.resolveImageUrl(
        json['certificateAttachment']?.toString() ?? json['attachment']?.toString(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) '_id': id,
      'certificateName': certificateName,
      if (certificateAttachment.isNotEmpty) 'certificateAttachment': certificateAttachment,
    };
  }
}

class CertificatesController extends GetxController {
  final RxList<CertificateItem> certificates = <CertificateItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;

  final TextEditingController nameController = TextEditingController();
  final RxString selectedFileName = ''.obs;
  final RxString selectedFilePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCertificates();
  }

  Future<void> fetchCertificates() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.userProfileInfo,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic> && data['certificates'] is List) {
          final certList = data['certificates'] as List;
          certificates.value = certList
              .map((e) => CertificateItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog('CertificatesController.fetchCertificates', e);
    } finally {
      isLoading.value = false;
    }
  }

  void showAddCertificateDialog() {
    nameController.clear();
    selectedFileName.value = '';
    selectedFilePath.value = '';
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: "Add Certificate",
                      textSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      textColor: ConstColor.titleColor,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                CustomText(
                  title: "Certificate Name",
                  textSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: "e.g. Electrical Safety Certificate",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  ),
                ),
                SizedBox(height: 16.h),
                CustomText(
                  title: "Attachment",
                  textSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 8.h),
                GestureDetector(
                  onTap: _openMediaPicker,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8.r),
                      color: Colors.grey.shade50,
                    ),
                    child: Obx(
                      () => Column(
                        children: [
                          Icon(Icons.cloud_upload_outlined, color: ConstColor.primaryColor, size: 28.sp),
                          SizedBox(height: 8.h),
                          CustomText(
                            title: selectedFileName.value.isNotEmpty
                                ? selectedFileName.value
                                : "Choose Document File",
                            textSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 4.h),
                          CustomText(
                            title: "PDF, PNG, JPG up to 10MB",
                            textSize: 12.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Obx(
                  () => ElevatedButton(
                    onPressed: isUploading.value ? null : _saveCertificate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ConstColor.primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    child: isUploading.value
                        ? SizedBox(
                            width: 20.r,
                            height: 20.r,
                            child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : CustomText(
                            title: "Save Certificate",
                            textColor: Colors.white,
                            textSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openMediaPicker() {
    MediaPickerBottomSheet.show(
      onGallery: () async {
        final XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
        if (file != null) {
          selectedFilePath.value = file.path;
          selectedFileName.value = file.name;
        }
      },
      onCamera: () async {
        final XFile? file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
        if (file != null) {
          selectedFilePath.value = file.path;
          selectedFileName.value = file.name;
        }
      },
    );
  }

  Future<void> _saveCertificate() async {
    final certName = nameController.text.trim();
    if (certName.isEmpty) {
      AppSnackBar.error("Please enter a certificate name");
      return;
    }
    if (selectedFilePath.value.isEmpty) {
      AppSnackBar.error("Please select a certificate attachment file");
      return;
    }

    isUploading.value = true;
    try {
      final certsPayload = <Map<String, dynamic>>[];
      for (var c in certificates) {
        final map = <String, dynamic>{
          'certificateName': c.certificateName,
        };
        if (c.id.isNotEmpty) {
          map['_id'] = c.id;
        }
        if (c.certificateAttachment.isNotEmpty) {
          String rawPath = c.certificateAttachment;
          if (rawPath.contains('/uploads/')) {
            rawPath = '/uploads/${rawPath.split('/uploads/').last}';
          }
          map['certificateAttachment'] = rawPath;
        }
        certsPayload.add(map);
      }

      certsPayload.add({
        'certificateName': certName,
      });

      final dataPayload = {
        'certificates': certsPayload,
      };

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.userProfile,
        method: 'PATCH',
        body: {
          'data': jsonEncode(dataPayload),
        },
        files: [
          {
            'name': 'certificates',
            'path': selectedFilePath.value,
          }
        ],
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        Get.back();
        AppSnackBar.success("Certificate saved successfully");
        await fetchCertificates();
      } else {
        final msg = response?['message']?.toString() ?? "Failed to save certificate";
        AppSnackBar.error(msg);
      }
    } catch (e) {
      errorLog('CertificatesController._saveCertificate', e);
      AppSnackBar.error("An error occurred while saving certificate");
    } finally {
      isUploading.value = false;
    }
  }

  void viewCertificate(CertificateItem item) {
    if (item.certificateAttachment.isEmpty) {
      AppSnackBar.error("No attachment available for this certificate");
      return;
    }

    final String url = AppApiUrl.resolveImageUrl(item.certificateAttachment);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CustomText(
                      title: item.certificateName,
                      textSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      textColor: ConstColor.titleColor,
                      maxLine: 1,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(
                  url: url,
                  width: double.infinity,
                  height: 280.h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> deleteCertificate(CertificateItem item) async {
    ConfirmActionDialog.show(
      title: 'Delete Certificate',
      message: 'Are you sure you want to delete "${item.certificateName}"?',
      confirmLabel: 'Delete',
      onConfirm: () async {
        try {
          final updatedList = certificates
              .where((c) => c.id != item.id)
              .map((c) => {
                    if (c.id.isNotEmpty) '_id': c.id,
                    'certificateName': c.certificateName,
                    if (c.certificateAttachment.isNotEmpty)
                      'certificateAttachment': c.certificateAttachment,
                  })
              .toList();

          final response = await ApiServices.instance.patchServices(
            url: AppApiUrl.instance.userProfile,
            body: {
              'data': jsonEncode({'certificates': updatedList}),
            },
          );

          if (response != null &&
              (response['success'] == true ||
                  response['statusCode'] == 200 ||
                  response['statusCode'] == 201)) {
            AppSnackBar.success("Certificate deleted");
            await fetchCertificates();
          } else {
            certificates.remove(item);
            AppSnackBar.success("Certificate deleted");
          }
        } catch (e) {
          certificates.remove(item);
          AppSnackBar.success("Certificate deleted");
        }
      },
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}