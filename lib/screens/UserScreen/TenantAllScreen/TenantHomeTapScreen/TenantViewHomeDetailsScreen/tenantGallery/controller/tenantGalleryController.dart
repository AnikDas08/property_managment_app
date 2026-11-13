import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';

class TenantGalleryController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<String> galleryImages = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFlatGalleryPhotos();
  }

  Future<void> fetchFlatGalleryPhotos() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantMyTenancy,
      );

      appLog("Tenant Gallery My Tenancy Response: $response");

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null && data['flat'] != null && data['flat'] is Map<String, dynamic>) {
          final flat = data['flat'] as Map<String, dynamic>;
          if (flat['flatPhotos'] != null && flat['flatPhotos'] is List) {
            final List<dynamic> photos = flat['flatPhotos'];
            final List<String> resolvedList = [];
            for (var item in photos) {
              if (item != null && item.toString().trim().isNotEmpty) {
                final resolved = AppApiUrl.resolveImageUrl(item.toString());
                if (resolved.isNotEmpty) {
                  resolvedList.add(resolved);
                }
              }
            }
            galleryImages.value = resolvedList;
          }
        }
      }
    } catch (e) {
      errorLog("fetchFlatGalleryPhotos error", e);
    } finally {
      isLoading.value = false;
    }
  }

  void onImageTap(String imagePath) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(16.r),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: AppImage(
                  path: imagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 8.r,
              right: 8.r,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: EdgeInsets.all(6.r),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
