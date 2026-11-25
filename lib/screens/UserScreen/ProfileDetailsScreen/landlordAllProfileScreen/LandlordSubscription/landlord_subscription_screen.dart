import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/landlord_subscription_controller.dart';

class LandlordSubscriptionScreen extends StatelessWidget {
  const LandlordSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LandlordSubscriptionController>(
      init: LandlordSubscriptionController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: 'My Subscription',
            showBack: true,
          ),
          body: SafeArea(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.subscription.value == null) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                );
              }

              final sub = controller.subscription.value;
              if (sub == null || !sub.hasActiveSubscription) {
                return Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        title: 'No active subscription',
                        textSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.titleColor,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8.h),
                      CustomText(
                        title: 'Choose a package to get started.',
                        textSize: 13.sp,
                        textColor: ConstColor.bodyColor,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20.h),
                      CustomElevatedButton(
                        onPressed: controller.managePlan,
                        color: ConstColor.primaryColor,
                        child: CustomText(
                          title: 'View packages',
                          textColor: Colors.white,
                          textSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: ConstColor.primaryColor,
                onRefresh: controller.fetchMySubscription,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: ConstColor.dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CustomText(
                                  title: 'CURRENT PLAN',
                                  textSize: 11.sp,
                                  fontWeight: FontWeight.w700,
                                  textColor: ConstColor.primaryColor,
                                ),
                                const Spacer(),
                                if (sub.status.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ConstColor.tenantIconColor
                                          .withAlpha(20),
                                      borderRadius: BorderRadius.circular(20.r),
                                    ),
                                    child: CustomText(
                                      title: sub.status.toUpperCase(),
                                      textSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      textColor: ConstColor.tenantIconColor,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            CustomText(
                              title: sub.planName,
                              textSize: 20.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                            ),
                            SizedBox(height: 8.h),
                            CustomText(
                              title: sub.subtitle,
                              textSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              textColor: ConstColor.bodyColor,
                            ),
                            if (sub.isTrial) ...[
                              SizedBox(height: 6.h),
                              CustomText(
                                title: 'Trial period',
                                textSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.primaryColor,
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: ConstColor.dividerColor),
                        ),
                        child: Column(
                          children: [
                            _UsageRow(
                              label: 'Properties',
                              used: sub.propertiesCount,
                              max: sub.maxProperties,
                              remaining: sub.propertiesRemaining,
                              isUnlimited: sub.isPropertiesUnlimited,
                            ),
                            SizedBox(height: 12.h),
                            _UsageRow(
                              label: 'Flats',
                              used: sub.flatsCount,
                              max: sub.maxFlats,
                              remaining: sub.flatsRemaining,
                              isUnlimited: sub.isFlatsUnlimited,
                            ),
                          ],
                        ),
                      ),
                      if (sub.features.isNotEmpty) ...[
                        SizedBox(height: 14.h),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border:
                                Border.all(color: ConstColor.dividerColor),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: sub.features.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 1,
                              color: ConstColor.dividerColor,
                            ),
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 16.h,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      color: ConstColor.tenantIconColor,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: CustomText(
                                        title: sub.features[index],
                                        textSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        textColor: ConstColor.titleColor,
                                        maxLine: 3,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      SizedBox(height: 24.h),
                      CustomElevatedButton(
                        onPressed: controller.managePlan,
                        color: ConstColor.primaryColor,
                        child: CustomText(
                          title: 'Manage Plan',
                          textColor: Colors.white,
                          textSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _UsageRow extends StatelessWidget {
  const _UsageRow({
    required this.label,
    required this.used,
    required this.max,
    required this.remaining,
    this.isUnlimited = false,
  });

  final String label;
  final int used;
  final int max;
  final int remaining;
  final bool isUnlimited;

  @override
  Widget build(BuildContext context) {
    final unlimited = isUnlimited || max < 0;
    final progress = unlimited || max <= 0 ? 0.0 : (used / max).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomText(
              title: label,
              textSize: 13.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.titleColor,
            ),
            const Spacer(),
            CustomText(
              title: unlimited ? '$used / Unlimited' : '$used / $max',
              textSize: 12.sp,
              textColor: ConstColor.bodyColor,
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6.h,
            backgroundColor: ConstColor.dividerColor,
            color: (!unlimited && remaining <= 0)
                ? ConstColor.errorColor
                : ConstColor.primaryColor,
          ),
        ),
        SizedBox(height: 4.h),
        CustomText(
          title: unlimited ? 'Unlimited remaining' : '$remaining remaining',
          textSize: 11.sp,
          textColor: ConstColor.bodyColor,
        ),
      ],
    );
  }
}
