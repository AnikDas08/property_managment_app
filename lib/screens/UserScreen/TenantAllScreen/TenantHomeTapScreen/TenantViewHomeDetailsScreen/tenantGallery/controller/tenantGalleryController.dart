import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';

class TenantGalleryController extends GetxController {
  final RxList<String> galleryImages = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleImages();
  }

  void _loadSampleImages() {
    galleryImages.assignAll([
      'assets/images/onboarding_img.png',
      'assets/images/onboarding_img.png',
      'assets/images/onboarding_img_2.png',
      'assets/images/onboarding_img_3.png',
    ]);
  }

  void onImageTap(String imagePath) {
    final bool isAsset = imagePath.startsWith('assets/');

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
                  path: isAsset ? imagePath : null,
                  filePath: isAsset ? null : imagePath,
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
