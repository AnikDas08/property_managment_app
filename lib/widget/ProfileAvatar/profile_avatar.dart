import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/profile_initials.dart';
import '../AppImage/app_image.dart';
import '../text/custom_text.dart';

/// Circular (or rounded) profile image with name-initials fallback.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.url,
    this.name,
    this.size = 40,
    this.isCircle = true,
    this.borderRadius,
  });

  final String? url;
  final String? name;
  final double size;
  final bool isCircle;
  final double? borderRadius;

  bool get _hasUrl {
    final u = url?.trim() ?? '';
    return u.isNotEmpty && !u.toLowerCase().contains('null');
  }

  @override
  Widget build(BuildContext context) {
    final radius = isCircle ? size / 2 : (borderRadius ?? 12);
    final initials = ProfileInitials.fromName(name);
    final bg = ProfileInitials.colorFromName(name);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius.r),
      child: SizedBox(
        width: size.r,
        height: size.r,
        child: _hasUrl
            ? AppImage(
                url: url,
                name: name,
                width: size.r,
                height: size.r,
                fit: BoxFit.cover,
              )
            : Container(
                width: size.r,
                height: size.r,
                alignment: Alignment.center,
                color: bg.withAlpha(28),
                child: CustomText(
                  title: initials,
                  textSize: (size * 0.36).sp,
                  fontWeight: FontWeight.w700,
                  textColor: bg,
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    );
  }
}
