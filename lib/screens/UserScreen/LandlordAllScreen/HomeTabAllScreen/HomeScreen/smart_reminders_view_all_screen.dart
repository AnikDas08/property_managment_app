import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/home_controller.dart';
import 'widget/home_reminder_tile.dart';

class SmartRemindersViewAllScreen extends StatelessWidget {
  const SmartRemindersViewAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.smartReminders,
        showBack: true,
      ),
      body: Obx(() {
        if (controller.reminders.isEmpty) {
          return Center(
            child: CustomText(
              title: "No smart reminders found",
              textSize: 14.sp,
              textColor: ConstColor.bodyColor,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchDashboard,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            itemCount: controller.reminders.length,
            separatorBuilder: (_, __) => SizedBox(height: 10.h),
            itemBuilder: (context, index) {
              final reminder = controller.reminders[index];
              return HomeReminderTile(
                data: reminder,
                onTap: () => controller.onReminderTap(reminder),
              );
            },
          ),
        );
      }),
    );
  }
}

