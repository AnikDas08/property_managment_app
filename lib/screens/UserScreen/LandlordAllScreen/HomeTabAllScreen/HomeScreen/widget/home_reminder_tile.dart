import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../model/home_dashboard_model.dart';

class HomeReminderTile extends StatelessWidget {
  const HomeReminderTile({super.key, required this.data, this.onTap});

  final ReminderItemModel data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withAlpha(12),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
            BoxShadow(
              color: const Color(0xFF0F172A).withAlpha(18),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 3.w, color: data.iconColor),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      children: [
                        CustomIconBadge(
                          icon: data.icon,
                          svgPath: data.svgPath,
                          iconColor: data.iconColor,
                          backgroundColor: data.iconBg,
                          size: 42,
                          isCircle: false,
                          borderRadius: 12,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomText(
                                title: data.title,
                                textSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.titleColor,
                                maxLine: 1,
                              ),
                              SizedBox(height: 2.h),
                              CustomText(
                                title: data.subtitle,
                                textSize: 12.sp,
                                textColor: ConstColor.bodyColor,
                                maxLine: 1,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: ConstColor.bodyColor,
                          size: 20.sp,
                        ),
                      ],
                    ),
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

