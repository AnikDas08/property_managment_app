import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'Controller/earnings_payouts_controller.dart';

class EarningsPayoutsScreen extends StatelessWidget {
  const EarningsPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EarningsPayoutsController>(
      init: EarningsPayoutsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Earnings & Payouts",
            showBack: true,
          ),
          body: SafeArea(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: controller.earnings.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final earning = controller.earnings[index];
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Row(
                    children: [
                      CustomIconBadge(
                        icon: Icons.south_west_rounded,
                        iconColor: ConstColor.tenantIconColor,
                        backgroundColor: ConstColor.tenantIconBg,
                        size: 40,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: earning.title,
                              textSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.titleColor,
                            ),
                            SizedBox(height: 4.h),
                            CustomText(
                              title: earning.date,
                              textSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              textColor: ConstColor.bodyColor,
                            ),
                          ],
                        ),
                      ),
                      CustomText(
                        title: earning.amount,
                        textSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.tenantIconColor,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
