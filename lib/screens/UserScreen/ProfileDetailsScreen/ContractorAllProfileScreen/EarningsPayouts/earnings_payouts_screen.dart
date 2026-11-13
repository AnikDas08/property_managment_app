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
    final controller = Get.put(EarningsPayoutsController());

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(
        title: "Earnings & Payouts",
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchEarningsHistory,
          color: ConstColor.primaryColor,
          backgroundColor: Colors.white,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final summary = controller.summary.value;
            final list = controller.earnings;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCard(summary),
                  SizedBox(height: 24.h),
                  CustomText(
                    title: "Recent Transactions",
                    textSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 12.h),
                  if (list.isNotEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: list.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final earning = list[index];
                        final String dateSub = earning.jobId.isNotEmpty
                            ? "${earning.jobId} · ${earning.date}"
                            : earning.date;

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
                                      maxLine: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 4.h),
                                    CustomText(
                                      title: dateSub,
                                      textSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      textColor: ConstColor.bodyColor,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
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
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Center(
                        child: CustomText(
                          title: "No earnings history found.",
                          textSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(EarningsSummary summary) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            title: "TOTAL EARNINGS",
            textSize: 11.sp,
            fontWeight: FontWeight.w700,
            textColor: ConstColor.bodyColor,
            letterSpacing: 0.5,
          ),
          SizedBox(height: 6.h),
          CustomText(
            title: summary.formattedTotalEarnings,
            textSize: 28.sp,
            fontWeight: FontWeight.w800,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 16.h),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      title: "This Month",
                      textSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      textColor: ConstColor.bodyColor,
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      title: summary.formattedThisMonthEarnings,
                      textSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 30.h,
                color: const Color(0xFFF1F5F9),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        title: "Pending Payouts",
                        textSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        textColor: ConstColor.bodyColor,
                      ),
                      SizedBox(height: 4.h),
                      CustomText(
                        title: summary.formattedPendingPayouts,
                        textSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        textColor: const Color(0xFFD97706),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
