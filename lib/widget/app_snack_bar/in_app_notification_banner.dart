import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../constant/const_color.dart';
import '../text/custom_text.dart';

/// Heads-up style banner shown at the top while the app is open
/// (no Firebase / system permission needed). Same look on Android and iOS:
/// slides down, tap to open, swipe up to dismiss.
class InAppNotificationBanner {
  InAppNotificationBanner._();

  static void show({
    required String title,
    String body = '',
    VoidCallback? onTap,
    IconData icon = Icons.notifications_active_outlined,
    int seconds = 4,
  }) {
    if (title.trim().isEmpty && body.trim().isEmpty) return;

    // Only one banner at a time — newest wins.
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    HapticFeedback.lightImpact();

    Get.showSnackbar(
      GetSnackBar(
        snackPosition: SnackPosition.TOP,
        snackStyle: SnackStyle.FLOATING,
        dismissDirection: DismissDirection.up,
        isDismissible: true,
        duration: Duration(seconds: seconds),
        animationDuration: const Duration(milliseconds: 350),
        forwardAnimationCurve: Curves.easeOutCubic,
        reverseAnimationCurve: Curves.easeInCubic,
        backgroundColor: Colors.white,
        borderRadius: 14.r,
        margin: EdgeInsets.only(top: 8.h, left: 12.w, right: 12.w),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        boxShadows: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        onTap: (_) {
          SchedulerBinding.instance.addPostFrameCallback((_) {
            Get.closeCurrentSnackbar();
            onTap?.call();
          });
        },
        messageText: _BannerContent(
          title: title.trim(),
          body: body.trim(),
          icon: icon,
        ),
      ),
    );
  }
}

class _BannerContent extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;

  const _BannerContent({
    required this.title,
    required this.body,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: ConstColor.primaryColor.withAlpha(25),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            icon,
            color: ConstColor.primaryColor,
            size: 20.r,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      title: title.isNotEmpty ? title : 'New notification',
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.titleColor,
                      maxLine: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  CustomText(
                    title: 'now',
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                ],
              ),
              if (body.isNotEmpty)
                CustomText(
                  title: body,
                  top: 2.h,
                  textSize: 13.sp,
                  textColor: const Color(0xFF475569),
                  maxLine: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
