import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/TenantServicesMetersController.dart';

class TenantServicesMetersScreen extends GetView<TenantServicesMetersController> {
  const TenantServicesMetersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantServicesMetersController>()) {
      Get.put(TenantServicesMetersController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.servicesAndMetersLabel,
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => await controller.fetchServicesAndMeters(),
          child: Obx(
            () => controller.isLoading.value
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 200.h),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  )
                : controller.categories.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 200.h),
                          Center(
                            child: CustomText(
                              title: "No utilities or services found",
                              textSize: 14.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                          ),
                        ],
                      )
                    : GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                        itemCount: controller.categories.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (context, index) {
                          final category = controller.categories[index];
                          return _ServiceCategoryCardTile(
                            category: category,
                            onTap: () => controller.onCategoryTap(category),
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }
}

class _ServiceCategoryCardTile extends StatelessWidget {
  const _ServiceCategoryCardTile({
    required this.category,
    required this.onTap,
  });

  final ServiceMeterCategoryModel category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.r),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //=========Card Image with Circular Icon Overlay=========//
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: AppImage(
                    path: category.cardImageUrl,
                    width: double.infinity,
                    height: 95.h,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8.r,
                  left: 8.r,
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category.icon,
                      size: 15.sp,
                      color: ConstColor.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),

            //=========Title & Arrow Row=========//
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: CustomText(
                    title: category.title,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16.sp,
                  color: ConstColor.bodyColor,
                ),
              ],
            ),
            SizedBox(height: 2.h),

            //=========Subtitle=========//
            CustomText(
              title: category.subtitle,
              textSize: 11.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
              maxLine: 2,
              textHeight: 1.3,
            ),
          ],
        ),
      ),
    );
  }
}
