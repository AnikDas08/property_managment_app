import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'controller/tenantGalleryController.dart';

class TenantGalleryScreen extends GetView<TenantGalleryController> {
  const TenantGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantGalleryController>()) {
      Get.put(TenantGalleryController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.gallery,
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(
          () => GridView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            itemCount: controller.galleryImages.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              final imagePath = controller.galleryImages[index];
              final bool isAsset = imagePath.startsWith('assets/');

              return GestureDetector(
                onTap: () => controller.onImageTap(imagePath),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 6.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: AppImage(
                      path: isAsset ? imagePath : null,
                      filePath: isAsset ? null : imagePath,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
