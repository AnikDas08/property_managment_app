import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';

/// Rounded-square avatar with the blue camera badge. Tapping opens the shared media picker.
class PersonalInfoAvatarPicker extends StatelessWidget {
  final File? file;
  final String? url;
  final String? name;
  final VoidCallback onTap;

  const PersonalInfoAvatarPicker({
    super.key,
    this.file,
    this.url,
    this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double size = 72.w;

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18.r),
              child: SizedBox(
                width: size,
                height: size,
                child: file != null
                    ? AppImage(
                        filePath: file!.path,
                        name: name,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                      )
                    : ProfileAvatar(
                        url: url,
                        name: name,
                        size: 72,
                        isCircle: false,
                        borderRadius: 18,
                      ),
              ),
            ),
            Positioned(
              right: -6.w,
              bottom: -6.h,
              child: Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: ConstColor.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
