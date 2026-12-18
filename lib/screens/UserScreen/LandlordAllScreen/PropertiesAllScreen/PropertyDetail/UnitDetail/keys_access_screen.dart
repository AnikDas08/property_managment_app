// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/keys_access_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/unit_detail_controller.dart';
import 'dialog/key_set_dialogs.dart';

class KeysAccessScreen extends GetView<UnitDetailController> {
  const KeysAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: 'Keys & Access',
        actions: [
          GestureDetector(
            onTap: controller.startAddKeySet,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: ConstColor.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 16.sp,
                    color: Colors.white,
                  ),
                  SizedBox(width: 4.w),
                  CustomText(
                    title: 'Add Key Set',
                    textSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.keySetsRx.isEmpty) {
          return Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              children: [
                SizedBox(height: 60.h),
                CircleAvatar(
                  radius: 24.r,
                  backgroundColor: ConstColor.dividerColor,
                  child: Icon(
                    Icons.vpn_key_outlined,
                    color: ConstColor.bodyColor,
                  ),
                ),
                SizedBox(height: 12.h),
                CustomText(
                  title: 'No key sets for this filter',
                  textSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 4.h),
                CustomText(
                  title:
                      'Add front door, postbox, or fob records for this unit.',
                  textSize: 12.sp,
                  textColor: ConstColor.bodyColor,
                  textAlign: TextAlign.center,
                  maxLine: 2,
                ),
              ],
            ),
          );
        }
        return ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            ...controller.keySetsRx.map(
              (k) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: GestureDetector(
                  onTap: () => KeySetDialogs.showDetail(k, controller),
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.vpn_key_outlined,
                          size: 18.sp,
                          color: ConstColor.primaryColor,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                title: k.keyType,
                                textSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.titleColor,
                              ),
                              if (k.heldBy.trim().isNotEmpty) ...[
                                SizedBox(height: 2.h),
                                CustomText(
                                  title: 'Held by ${_capitalize(k.heldBy.trim())}',
                                  textSize: 11.sp,
                                  textColor: ConstColor.bodyColor,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18.sp,
                          color: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// "tenant" → "Tenant", "landlord" → "Landlord".
String _capitalize(String v) =>
    v.isEmpty ? v : v[0].toUpperCase() + v.substring(1);
