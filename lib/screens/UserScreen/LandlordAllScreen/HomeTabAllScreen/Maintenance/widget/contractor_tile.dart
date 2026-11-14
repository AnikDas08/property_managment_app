// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/widget/contractor_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../model/contractor_model.dart';

class ContractorTile extends StatelessWidget {
  const ContractorTile({
    super.key,
    required this.data,
    this.trailing,
    this.subtitle,
    this.onTap,
  });

  final ContractorModel data;
  final Widget? trailing;
  final String? subtitle;
  final VoidCallback? onTap;

  IconData get _roleIcon {
    final role = data.roleLabel.toLowerCase();
    if (role.contains('electric')) return Icons.bolt_rounded;
    if (role.contains('heat') || role.contains('gas') || role.contains('boiler')) {
      return Icons.local_fire_department_rounded;
    }
    if (role.contains('plumb')) return Icons.build_rounded;
    return Icons.handyman_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              ProfileAvatar(
                url: data.avatarUrl,
                name: data.name,
                size: 44,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CustomText(
                            title: data.name,
                            textSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                            maxLine: 1,
                          ),
                        ),
                        if (data.isSuggested) ...[
                          SizedBox(width: 6.w),
                          CustomStatusChip(
                            label: ConstString.suggested,
                            color: ConstColor.primaryColor,
                            backgroundColor: ConstColor.infoBg,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: data.roleColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_roleIcon, size: 12.sp, color: data.roleColor),
                          SizedBox(width: 4.w),
                          CustomText(
                            title: data.roleLabel,
                            textSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            textColor: data.roleColor,
                          ),
                        ],
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 4.h),
                      CustomText(
                        title: subtitle!,
                        textSize: 11.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 8.w),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
