// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/service_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/FullScreenImageViewer/full_screen_image_viewer.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../../../HomeTabAllScreen/Finance/payment_record_detail_screen.dart';
import '../controller/property_detail_controller.dart';
import '../model/bin_schedule_model.dart';
import '../model/service_model.dart';
import '../widget/bin_schedule_section.dart';

class ServiceDetailScreen extends GetView<PropertyDetailController> {
  const ServiceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final data = controller.selectedService.value;
      if (data == null) return const Scaffold(body: SizedBox.shrink());

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: data.type.label,
          actions: [
            Center(
              child: GestureDetector(
                onTap: controller.openServiceEdit,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.white.withAlpha(80)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: ConstString.edit,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              if (data.photos.isNotEmpty) ...[
                if (data.photos.length == 1)
                  GestureDetector(
                    onTap: () => FullScreenImageViewer.show(
                      data.photos.first,
                      title: data.type.label,
                      gallery: data.photos,
                      initialIndex: 0,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: AppImage(
                        url: (data.photos.first.startsWith('http') ||
                                data.photos.first.startsWith('/'))
                            ? data.photos.first
                            : null,
                        filePath: (!data.photos.first.startsWith('http') &&
                                !data.photos.first.startsWith('/'))
                            ? data.photos.first
                            : null,
                        width: double.infinity,
                        height: 160.h,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Photos (${data.photos.length})',
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                          ),
                          CustomText(
                            title: 'Tap to view',
                            textSize: 11.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      SizedBox(
                        height: 150.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: data.photos.length,
                          separatorBuilder: (context, index) => SizedBox(width: 10.w),
                          itemBuilder: (context, index) {
                            final photo = data.photos[index];
                            final isNetwork =
                                photo.startsWith('http') || photo.startsWith('/');
                            return GestureDetector(
                              onTap: () => FullScreenImageViewer.show(
                                photo,
                                title:
                                    '${data.type.label} (${index + 1}/${data.photos.length})',
                                gallery: data.photos,
                                initialIndex: index,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14.r),
                                child: Stack(
                                  children: [
                                    AppImage(
                                      url: isNetwork ? photo : null,
                                      filePath: !isNetwork ? photo : null,
                                      width: 190.w,
                                      height: 150.h,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      bottom: 6.h,
                                      right: 6.w,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(160),
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                        ),
                                        child: CustomText(
                                          title:
                                              '${index + 1}/${data.photos.length}',
                                          textSize: 10.sp,
                                          textColor: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 14.h),
              ],
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
                ),
                child: Column(
                  children: () {
                    final visibleFields = data.type == ServiceType.council
                        ? data.fields.where((f) => f.key != 'bins').toList()
                        : data.fields;
                    return visibleFields.asMap().entries.map((e) {
                      return DetailRow(
                        label: e.value.label,
                        value: e.value.value.isEmpty ? '-' : e.value.value,
                        isLast: e.key == visibleFields.length - 1,
                      );
                    }).toList();
                  }(),
                ),
              ),
              if (data.type == ServiceType.council) ...[
                SizedBox(height: 14.h),
                BinScheduleViewSection(
                  bins: BinScheduleModel.parse(data.fieldValue('bins')),
                  onTap: controller.openServiceEdit,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
