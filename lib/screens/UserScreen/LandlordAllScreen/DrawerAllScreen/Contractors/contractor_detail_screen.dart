// lib/screens/UserScreen/LandlordAllScreen/Contractors/contractor_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../utils/phone_dialer.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/contractors_controller.dart';

class ContractorDetailScreen extends GetView<ContractorsController> {
  const ContractorDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final c = controller.selectedContractor.value;
      if (c == null) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: ConstColor.primaryColor),
          ),
        );
      }

      final ratingValue = c.rating;
      final ratingText = ratingValue != null
          ? (ratingValue % 1 == 0
              ? ratingValue.toStringAsFixed(0)
              : ratingValue.toStringAsFixed(1))
          : '0';
      final ratingLabel =
          '$ratingText${c.totalReviews > 0 ? ' · ${c.totalReviews}' : ''}';

      return Scaffold(
        backgroundColor: ConstColor.screenBackground,
        appBar: GlobalAppBar(title: ConstString.contractors),
        body: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.all(16.r),
                children: [
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: ConstColor.titleColor.withAlpha(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(32.r),
                          child: AppImage(
                            url: c.avatarUrl,
                            width: 64.r,
                            height: 64.r,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: CustomText(
                                title: c.name,
                                textSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                textColor: ConstColor.titleColor,
                                textAlign: TextAlign.center,
                                maxLine: 2,
                              ),
                            ),
                            if (c.isVerified) ...[
                              SizedBox(width: 4.w),
                              Icon(
                                Icons.verified_rounded,
                                size: 16.sp,
                                color: ConstColor.primaryColor,
                              ),
                            ],
                          ],
                        ),
                        if (c.companyName != null &&
                            c.companyName!.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          CustomText(
                            title: c.companyName!,
                            textSize: 12.sp,
                            textColor: ConstColor.bodyColor,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        SizedBox(height: 8.h),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8.w,
                          runSpacing: 6.h,
                          children: [
                            ...c.trades.map(
                              (trade) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: c.roleColor.withAlpha(30),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: CustomText(
                                  title: trade,
                                  textSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: c.roleColor,
                                ),
                              ),
                            ),
                            if (c.trades.isEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: c.roleColor.withAlpha(30),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: CustomText(
                                  title: c.roleLabel,
                                  textSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: c.roleColor,
                                ),
                              ),
                            GestureDetector(
                              onTap: controller.openReviews,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ConstColor.contractorIconBg,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: 14.sp,
                                      color: Colors.amber,
                                    ),
                                    SizedBox(width: 2.w),
                                    CustomText(
                                      title: ratingLabel,
                                      textSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      textColor: ConstColor.titleColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (c.personalMessage != null &&
                            c.personalMessage!.isNotEmpty) ...[
                          SizedBox(height: 12.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(10.r),
                            decoration: BoxDecoration(
                              color: ConstColor.screenBackground,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: CustomText(
                              title: c.personalMessage!,
                              textSize: 12.sp,
                              textColor: ConstColor.bodyColor,
                              maxLine: 4,
                            ),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => openPhoneDialer(c.phone),
                                icon: Icon(
                                  Icons.call_outlined,
                                  size: 16.sp,
                                  color: ConstColor.titleColor,
                                ),
                                label: CustomText(
                                  title: ConstString.call,
                                  textSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.titleColor,
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: ConstColor.dividerColor,
                                  ),
                                  padding:
                                      EdgeInsets.symmetric(vertical: 12.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => controller.openMessage(c),
                                icon: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 16.sp,
                                  color: Colors.white,
                                ),
                                label: CustomText(
                                  title: ConstString.message,
                                  textSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: Colors.white,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ConstColor.primaryColor,
                                  padding:
                                      EdgeInsets.symmetric(vertical: 12.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: ConstColor.titleColor.withAlpha(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          title: ConstString.contactDetails,
                          textSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.bodyColor,
                          letterSpacing: 0.4,
                        ),
                        SizedBox(height: 10.h),
                        _ContactRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: c.phone ?? '-',
                          onTap: () => openPhoneDialer(c.phone),
                        ),
                        SizedBox(height: 10.h),
                        _ContactRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: c.email ?? '-',
                          onTap: () {
                            final email = c.email;
                            if (email == null || email.isEmpty) return;
                            Clipboard.setData(ClipboardData(text: email));
                            AppSnackBar.success('Email copied');
                          },
                        ),
                        if (c.companyName != null &&
                            c.companyName!.isNotEmpty) ...[
                          SizedBox(height: 10.h),
                          _ContactRow(
                            icon: Icons.business_outlined,
                            label: 'Company',
                            value: c.companyName!,
                          ),
                        ],
                        if (c.status != null && c.status!.isNotEmpty) ...[
                          SizedBox(height: 10.h),
                          _ContactRow(
                            icon: Icons.verified_user_outlined,
                            label: 'Status',
                            value: c.status!,
                          ),
                        ],
                        SizedBox(height: 10.h),
                        CustomText(
                          title: ConstString.tapToCopyDetails,
                          textSize: 11.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (controller.isLoadingDetail.value)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    color: ConstColor.primaryColor,
                    backgroundColor: ConstColor.infoBg,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: ConstColor.bodyColor),
          SizedBox(width: 8.w),
          Expanded(
            child: CustomText(
              title: label,
              textSize: 12.sp,
              textColor: ConstColor.bodyColor,
            ),
          ),
          Flexible(
            child: CustomText(
              title: value,
              textSize: 13.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.titleColor,
              textAlign: TextAlign.right,
              maxLine: 2,
            ),
          ),
        ],
      ),
    );
  }
}
