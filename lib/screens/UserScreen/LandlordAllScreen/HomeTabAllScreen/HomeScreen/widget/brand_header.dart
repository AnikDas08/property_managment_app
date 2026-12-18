// lib/common_widget/appbar/brand_header.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/text/custom_text.dart';

/// GlobalAppBar centerWidget — reused across every role's main tab screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.title, required this.tagline});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // App icon (26HQ logo) — 44×44, margins cropped so the logo reads larger.
        Image.asset(
          'assets/images/app_launcher_icon.png',
          width: 44.r,
          height: 44.r,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(title: title, textSize: 15.sp, fontWeight: FontWeight.w700, textColor: ConstColor.primaryColor),
            CustomText(title: tagline, textSize: 10.sp, textColor: ConstColor.bodyColor),
          ],
        ),
      ],
    );
  }
}