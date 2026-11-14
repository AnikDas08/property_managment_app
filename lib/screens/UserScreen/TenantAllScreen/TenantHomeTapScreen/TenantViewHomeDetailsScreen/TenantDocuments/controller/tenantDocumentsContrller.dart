import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../../../constant/app_api_url.dart';
import '../../../../../../../../constant/const_color.dart';
import '../../../../../../../../service/api/api_service.dart';
import '../../../../../../../../utils/log_print.dart';
import '../../../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../../../widget/text/custom_text.dart';

class TenantDocumentItemModel {
  final String rawPath;
  final String url;
  final String title;

  const TenantDocumentItemModel({
    required this.rawPath,
    required this.url,
    required this.title,
  });

  bool get isPdf {
    final lower = url.toLowerCase();
    return lower.endsWith('.pdf');
  }

  bool get isImage {
    final lower = url.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  String get fileTypeLabel {
    if (isPdf) return 'PDF Document';
    if (isImage) return 'Image Document';
    if (url.contains('.')) {
      return '${url.split('.').last.toUpperCase()} Document';
    }
    return 'Document';
  }

  factory TenantDocumentItemModel.fromPath(String path) {
    final resolvedUrl = AppApiUrl.resolveImageUrl(path);
    String title = path.split(RegExp(r'[/\\]')).last;
    if (title.isEmpty) title = 'Document';

    return TenantDocumentItemModel(
      rawPath: path,
      url: resolvedUrl,
      title: title,
    );
  }
}

class TenantDocumentController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxList<TenantDocumentItemModel> allDocuments = <TenantDocumentItemModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    isLoading.value = true;
    try {
      String tenantId = '';
      if (Get.arguments != null) {
        if (Get.arguments is String) {
          tenantId = Get.arguments as String;
        } else if (Get.arguments is Map) {
          final map = Get.arguments as Map;
          tenantId = map['id']?.toString() ??
              map['tenantId']?.toString() ??
              map['tenancyId']?.toString() ??
              '';
        }
      }

      if (tenantId.isEmpty) {
        final profileRes = await ApiServices.instance.getServices(
          AppApiUrl.instance.userProfileInfo,
        );
        if (profileRes != null && profileRes['success'] == true) {
          final data = profileRes['data'];
          if (data is Map<String, dynamic>) {
            tenantId = data['_id']?.toString() ?? '';
          }
        }
      }

      if (tenantId.isNotEmpty) {
        final response = await ApiServices.instance.getServices(
          AppApiUrl.instance.tenantDocuments(tenantId),
        );

        if (response != null && response['success'] == true) {
          final data = response['data'];
          if (data is Map<String, dynamic> && data['documents'] is List) {
            final docList = data['documents'] as List;
            allDocuments.value = docList
                .map((e) => TenantDocumentItemModel.fromPath(e.toString()))
                .toList();
          }
        }
      }
    } catch (e) {
      errorLog('TenantDocumentController.fetchDocuments', e);
    } finally {
      isLoading.value = false;
    }
  }

  List<TenantDocumentItemModel> get filteredDocuments {
    if (searchQuery.value.isEmpty) {
      return allDocuments;
    }
    return allDocuments.where((doc) {
      return doc.title.toLowerCase().contains(searchQuery.value);
    }).toList();
  }

  void onDocumentTap(TenantDocumentItemModel doc) {
    if (doc.isImage) {
      _showImagePreviewDialog(doc);
    } else if (doc.isPdf) {
      _openPdf(doc);
    } else {
      _showImagePreviewDialog(doc);
    }
  }

  void _showImagePreviewDialog(TenantDocumentItemModel doc) {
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
                      title: doc.title,
                      textSize: 15.sp,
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
              SizedBox(height: 14.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(
                  url: doc.url,
                  width: double.infinity,
                  height: 320.h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 14.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPdf(TenantDocumentItemModel doc) async {
    try {
      final Uri uri = Uri.parse(doc.url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showImagePreviewDialog(doc);
      }
    } catch (e) {
      _showImagePreviewDialog(doc);
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}