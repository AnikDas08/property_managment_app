import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/AppImage/app_image.dart';
import '../../../../widget/text/custom_text.dart';

/// Reused across all 3 role Profile screens: avatar, name and one subtitle line.
class ProfileUserCard extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final String subtitle;
  final VoidCallback? onTap;

  const ProfileUserCard({
    super.key,
    this.avatarUrl,
    required this.name,
    required this.subtitle,
    this.onTap,
  });

  bool get _hasAvatar => avatarUrl != null && avatarUrl!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            ClipOval(
              child: _hasAvatar
                  ? AppImage(url: avatarUrl, width: 48.w, height: 48.w, fit: BoxFit.cover)
                  : Container(
                width: 48.w,
                height: 48.w,
                color: ConstColor.primaryColor.withAlpha(20),
                child: Icon(Icons.person_rounded, size: 26.sp, color: ConstColor.primaryColor),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: name,
                    textSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 2.h),
                  CustomText(title: subtitle, textSize: 12.sp, textColor: ConstColor.bodyColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



