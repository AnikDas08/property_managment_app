import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/notification_settings_controller.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationSettingsController>(
      init: NotificationSettingsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: 'Notification Settings',
            showBack: true,
          ),
          body: SafeArea(
            child: Obx(() {
              if (controller.isLoading.value && controller.settings.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                );
              }

              if (controller.settings.isEmpty) {
                return Center(
                  child: CustomText(
                    title: 'No notification settings',
                    textSize: 14.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                );
              }

              return ListView.separated(
                padding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                itemCount: controller.settings.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final setting = controller.settings[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: ConstColor.dividerColor),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: CustomText(
                            title: setting.title,
                            textSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            textColor: ConstColor.titleColor,
                          ),
                        ),
                        Obx(
                          () => CupertinoSwitch(
                            value: setting.isEnabled.value,
                            activeTrackColor: ConstColor.primaryColor,
                            onChanged: controller.isUpdating.value
                                ? null
                                : (value) =>
                                    controller.toggleSetting(index, value),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        );
      },
    );
  }
}
