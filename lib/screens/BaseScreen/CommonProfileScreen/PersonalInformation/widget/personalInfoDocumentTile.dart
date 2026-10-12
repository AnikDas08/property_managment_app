import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/text/custom_text.dart';

/// "ID document" upload tile: label (+ red asterisk), file name and a tap-to-change hint.
class PersonalInfoDocumentTile extends StatelessWidget {
  final String label;
  final bool required;
  final String? fileName;
  final bool hasError;
  final VoidCallback onTap;

  const PersonalInfoDocumentTile({
    super.key,
    required this.label,
    required this.required,
    required this.fileName,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasFile = fileName != null && fileName!.isNotEmpty;
    final Color borderColor = hasError ? ConstColor.errorColor : ConstColor.primaryColor.withAlpha(90);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              children: [
                CustomText(top: 0, bottom: 0, title: label, textSize: 13.sp, fontWeight: FontWeight.w600),
                if (required)
                  CustomText(
                    top: 0,
                    bottom: 0,
                    title: ' *',
                    textSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.errorColor,
                  ),
              ],
            ),
          ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: ConstColor.primaryColor.withAlpha(12),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: (hasFile ? Colors.green : ConstColor.primaryColor).withAlpha(30),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      hasFile ? Icons.task_outlined : Icons.upload_file_rounded,
                      size: 22.sp,
                      color: hasFile ? Colors.green.shade600 : ConstColor.primaryColor,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          top: 0,
                          bottom: 0,
                          title: hasFile ? fileName! : "Upload ID document",
                          textSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.titleColor,
                          maxLine: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        CustomText(
                          top: 0,
                          bottom: 0,
                          title: hasFile ? "Document uploaded · Tap to change" : "Tap to choose an image",
                          textSize: 12.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasError)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 4.w),
              child: CustomText(
                top: 0,
                bottom: 0,
                title: "This document is required",
                textSize: 11.sp,
                textColor: ConstColor.errorColor,
              ),
            ),
        ],
      ),
    );
  }
}