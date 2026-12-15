import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/widget/bin_schedule_section.dart';
import 'controller/tenant_bins_controller.dart';

/// Tenant view + edit of the property's bin collection schedule
/// (same layout as the landlord's Records → Bins screen).
class TenantBinsScreen extends StatelessWidget {
  const TenantBinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TenantBinsController());

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(title: 'Bins Collection', showBack: true),
      body: SafeArea(
        child: Obx(() {
          final loading = controller.isLoading.value; // keeps Obx reactive
          if (controller.propertyId.isEmpty) {
            return Center(
              child: CustomText(
                title: 'Property not found',
                textSize: 14.sp,
                textColor: ConstColor.bodyColor,
              ),
            );
          }
          if (loading &&
              controller.savedBins.every((b) => !b.isConfigured)) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: controller.fetchBins,
            child: ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                BinScheduleViewSection(bins: controller.savedBins.toList()),
                SizedBox(height: 18.h),
                BinScheduleEditSection(
                  bins: controller.editingBins.toList(),
                  onChanged: () => controller.editingBins.refresh(),
                ),
                SizedBox(height: 12.h),
                CustomElevatedButton(
                  onPressed:
                      controller.isSaving.value ? null : controller.saveBins,
                  icon: controller.isSaving.value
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
                    title: controller.isSaving.value
                        ? ConstString.saving
                        : ConstString.saveChanges,
                    textColor: Colors.white,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
