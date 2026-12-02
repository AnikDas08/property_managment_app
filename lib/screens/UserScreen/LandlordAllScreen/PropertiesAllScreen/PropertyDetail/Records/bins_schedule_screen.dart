import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/bin_schedule_model.dart';
import '../model/service_model.dart';
import '../widget/bin_schedule_section.dart';

class BinsScheduleScreen extends GetView<PropertyDetailController> {
  const BinsScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(title: 'Bins Collection'),
      body: SafeArea(
        child: Obx(() {
          final councilService = controller.services
              .firstWhereOrNull((s) => s.type == ServiceType.council);
          final parsedBins =
              BinScheduleModel.parse(councilService?.fieldValue('bins'));

          return ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              BinScheduleViewSection(bins: parsedBins),
              SizedBox(height: 18.h),
              BinScheduleEditSection(
                bins: controller.editingBins.toList(),
                onChanged: () => controller.editingBins.refresh(),
              ),
              SizedBox(height: 12.h),
              CustomElevatedButton(
                onPressed: controller.isSavingService.value
                    ? null
                    : controller.saveBinsFromRecords,
                icon: controller.isSavingService.value
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : null,
                child: CustomText(
                  title: controller.isSavingService.value
                      ? ConstString.saving
                      : ConstString.saveChanges,
                  textColor: Colors.white,
                  textSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

