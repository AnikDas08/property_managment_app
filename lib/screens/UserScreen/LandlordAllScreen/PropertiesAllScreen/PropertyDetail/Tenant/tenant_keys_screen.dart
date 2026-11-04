// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/tenant_keys_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../../../HomeTabAllScreen/Finance/payment_record_detail_screen.dart';
import '../controller/property_detail_controller.dart';

class TenantKeysScreen extends GetView<PropertyDetailController> {
  const TenantKeysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tenant = controller.selectedTenant.value;
      if (tenant == null) return const Scaffold(body: SizedBox.shrink());

      final keys = tenant.keySets;
      final loading = controller.isLoadingTenantKeys.value;

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(
          title: ConstString.keys,
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 6.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => controller.openEditKeys(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: ConstColor.dividerColor),
                      ),
                      child: CustomText(
                        title: ConstString.edit,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: controller.openAddTenantKey,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: ConstColor.primaryColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: CustomText(
                        title: ConstString.addLabel,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                )
              : keys.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 28.r,
                              backgroundColor: ConstColor.infoBg,
                              child: Icon(
                                Icons.vpn_key_outlined,
                                size: 28.sp,
                                color: ConstColor.primaryColor,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            CustomText(
                              title: 'No keys available',
                              textSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8.h),
                            CustomText(
                              title:
                                  'There are no key sets for this tenant yet. Create one to track access for this flat.',
                              textSize: 13.sp,
                              textColor: ConstColor.bodyColor,
                              textAlign: TextAlign.center,
                              maxLine: 3,
                            ),
                            SizedBox(height: 20.h),
                            GestureDetector(
                              onTap: controller.openAddTenantKey,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 12.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ConstColor.primaryColor,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: CustomText(
                                  title: 'Create key set',
                                  textSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      color: ConstColor.primaryColor,
                      onRefresh: controller.fetchTenantKeys,
                      child: ListView(
                        padding: EdgeInsets.all(16.r),
                        children: keys.map((k) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.r),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: ConstColor.titleColor.withAlpha(30),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding:
                                        EdgeInsets.only(top: 12.h, bottom: 4.h),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            title: k.keyType,
                                            textSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            textColor: ConstColor.titleColor,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          color: Colors.white,
                                          padding: EdgeInsets.zero,
                                          icon: Icon(
                                            Icons.more_vert_rounded,
                                            size: 18.sp,
                                            color: ConstColor.bodyColor,
                                          ),
                                          onSelected: (v) {
                                            if (v == 'edit') {
                                              controller.openEditKeys(key: k);
                                            } else if (v == 'delete') {
                                              controller
                                                  .confirmDeleteTenantKey(k);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.edit_outlined,
                                                    size: 16.sp,
                                                    color:
                                                        ConstColor.titleColor,
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  CustomText(
                                                    title: ConstString.edit,
                                                    textSize: 13.sp,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .delete_outline_rounded,
                                                    size: 16.sp,
                                                    color:
                                                        ConstColor.errorColor,
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  CustomText(
                                                    title: ConstString.delete,
                                                    textSize: 13.sp,
                                                    textColor:
                                                        ConstColor.errorColor,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  DetailRow(
                                    label: ConstString.quantity,
                                    value: 'x${k.quantity}',
                                  ),
                                  DetailRow(
                                    label: ConstString.location,
                                    value:
                                        k.location.isEmpty ? '—' : k.location,
                                  ),
                                  DetailRow(
                                    label: ConstString.heldBy,
                                    value: k.heldBy.isEmpty ? '—' : k.heldBy,
                                    isLast: true,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
        ),
      );
    });
  }
}
