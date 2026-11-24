// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/services_meters_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/service_model.dart';

class ServicesMetersScreen extends GetView<PropertyDetailController> {
  const ServicesMetersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: ConstString.servicesAndMeters),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              _SelectFlatCard(controller: controller),
              SizedBox(height: 16.h),
              if (controller.isLoadingUtilities.value)
                Container(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        color: ConstColor.primaryColor,
                      ),
                      SizedBox(height: 12.h),
                      CustomText(
                        title: 'Loading flat utilities...',
                        textSize: 12.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                )
              else ...[
                if (controller.selectedServicesFlat.value == null) ...[
                  CustomText(
                    title: 'Building Communal Services',
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 4.h),
                  CustomText(
                    title:
                        'Select a flat above to load and view its Gas, Electricity, Water & Wi-Fi utilities.',
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                    maxLine: 2,
                  ),
                  SizedBox(height: 12.h),
                ],
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    mainAxisExtent: 185.h,
                  ),
                  itemCount: controller.services.length,
                  itemBuilder: (context, index) {
                    final item = controller.services[index];
                    return _ServiceCard(
                      data: item,
                      onTap: () => controller.openServiceDetail(item),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectFlatCard extends StatelessWidget {
  const _SelectFlatCard({required this.controller});
  final PropertyDetailController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedFlat = controller.selectedServicesFlat.value;
      final isSelected = selectedFlat != null;
      final displayLabel =
          isSelected ? selectedFlat.displayTitle : 'Select Flat';

      return Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.door_front_door_outlined,
                  size: 16.sp,
                  color: ConstColor.primaryColor,
                ),
                SizedBox(width: 6.w),
                CustomText(
                  title: 'SELECT FLAT',
                  textSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.primaryColor,
                  letterSpacing: 0.5,
                ),
              ],
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () => _showFlatPickerBottomSheet(context, controller),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: ConstColor.dividerColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        title: displayLabel,
                        textSize: 13.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        textColor: isSelected
                            ? ConstColor.titleColor
                            : ConstColor.bodyColor.withAlpha(160),
                        maxLine: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20.sp,
                      color: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showFlatPickerBottomSheet(
      BuildContext context, PropertyDetailController controller) {
    if (controller.flats.isEmpty) {
      AppSnackBar.error('No flats available for this property');
      return;
    }

    Get.bottomSheet(
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: ConstColor.dividerColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    title: 'Select Flat',
                    textSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  if (controller.selectedServicesFlat.value != null)
                    GestureDetector(
                      onTap: () {
                        controller.selectedServicesFlat.value = null;
                        controller.flatUtilitiesData.value = null;
                        controller.updateServicesForSelectedFlat();
                        Get.back();
                      },
                      child: CustomText(
                        title: 'Clear',
                        textSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.errorColor,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: controller.flats.length,
                  separatorBuilder: (context, index) => Divider(
                    color: ConstColor.dividerColor,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final flat = controller.flats[index];
                    final isSelected =
                        controller.selectedServicesFlat.value?.id == flat.id;

                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      leading: Icon(
                        Icons.door_front_door_outlined,
                        color: isSelected
                            ? ConstColor.primaryColor
                            : ConstColor.bodyColor,
                      ),
                      title: CustomText(
                        title: flat.displayTitle,
                        textSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        textColor: isSelected
                            ? ConstColor.primaryColor
                            : ConstColor.titleColor,
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle_rounded,
                              color: ConstColor.primaryColor)
                          : null,
                      onTap: () {
                        Get.back();
                        controller.selectServicesFlat(flat);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.data, required this.onTap});
  final ServiceModel data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = data.photoPath;
    final isNetwork =
        photo != null && (photo.startsWith('http') || photo.startsWith('/'));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ConstColor.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                height: 92.h,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photo != null && photo.isNotEmpty
                        ? GestureDetector(
                            onTap: () => FullScreenImageViewer.show(
                              photo,
                              title: data.type.label,
                              gallery: data.photos,
                              initialIndex: 0,
                            ),
                            child: AppImage(
                              url: isNetwork ? photo : null,
                              filePath: !isNetwork ? photo : null,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            color: ConstColor.dividerColor.withAlpha(60),
                            child: Center(
                              child: Icon(
                                data.type.icon,
                                size: 36.sp,
                                color: ConstColor.bodyColor.withAlpha(100),
                              ),
                            ),
                          ),
                    if (data.photos.length > 1)
                      Positioned(
                        bottom: 6.h,
                        right: 6.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(160),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.photo_library_outlined,
                                  size: 10.sp, color: Colors.white),
                              SizedBox(width: 3.w),
                              CustomText(
                                title: '${data.photos.length}',
                                textSize: 10.sp,
                                textColor: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6.h,
                      left: 6.w,
                      child: Container(
                        width: 26.r,
                        height: 26.r,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(25),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            data.type.icon,
                            size: 14.sp,
                            color: ConstColor.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                CustomText(
                  title: data.type.label,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16.sp,
                  color: ConstColor.bodyColor,
                ),
              ],
            ),
            SizedBox(height: 3.h),
            CustomText(
              title: data.summaryLine,
              textSize: 10.sp,
              textColor: ConstColor.bodyColor,
              maxLine: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
