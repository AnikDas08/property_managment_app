import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/subscription_packages_controller.dart';

class SubscriptionPackagesScreen extends StatelessWidget {
  const SubscriptionPackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionPackagesController>(
      init: SubscriptionPackagesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: 'Subscription Package',
            showBack: true,
          ),
          body: SafeArea(
            child: Obx(() {
              final isLoading = controller.isLoading.value;
              final packages = controller.packages.toList();
              final selectedId = controller.selectedPackageId.value;
              final isYearly = controller.isYearly.value;
              final isCheckingOut = controller.isCheckingOut.value;

              if (isLoading && packages.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ConstColor.primaryColor,
                  ),
                );
              }

              if (packages.isEmpty) {
                return Center(
                  child: CustomText(
                    title: 'No packages available',
                    textSize: 14.sp,
                    textColor: ConstColor.bodyColor,
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                    child: _BillingToggle(
                      isYearly: isYearly,
                      onChanged: controller.setBillingYearly,
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: ConstColor.primaryColor,
                      onRefresh: controller.fetchPackages,
                      child: ListView.separated(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                        itemCount: packages.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final package = packages[index];
                          return _PackageCard(
                            key: ValueKey(package.id),
                            package: package,
                            selected: selectedId == package.id,
                            isYearly: isYearly,
                            onTap: () => controller.selectPackage(package.id),
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                    child: Column(
                      children: [
                        CustomElevatedButton(
                          onPressed: isCheckingOut
                              ? null
                              : controller.continueWithPackage,
                          color: ConstColor.primaryColor,
                          child: isCheckingOut
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : CustomText(
                                  title: 'Continue',
                                  textColor: Colors.white,
                                  textSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                        ),
                        SizedBox(height: 10.h),
                        TextButton(
                          onPressed: controller.openMySubscription,
                          child: CustomText(
                            title: 'View my subscription',
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }
}

class _BillingToggle extends StatelessWidget {
  const _BillingToggle({
    required this.isYearly,
    required this.onChanged,
  });

  final bool isYearly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleChip(
              label: 'Monthly',
              selected: !isYearly,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ToggleChip(
              label: 'Yearly',
              selected: isYearly,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: selected ? ConstColor.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        alignment: Alignment.center,
        child: CustomText(
          title: label,
          textSize: 13.sp,
          fontWeight: FontWeight.w600,
          textColor: selected ? Colors.white : ConstColor.bodyColor,
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    super.key,
    required this.package,
    required this.selected,
    required this.isYearly,
    required this.onTap,
  });

  final SubscriptionPackageModel package;
  final bool selected;
  final bool isYearly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: selected
                ? ConstColor.primaryColor.withAlpha(15)
                : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color:
                  selected ? ConstColor.primaryColor : ConstColor.dividerColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      title: package.name,
                      textSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                    ),
                  ),
                  if (package.isPopular)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: ConstColor.primaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        title: 'Popular',
                        textSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.primaryColor,
                      ),
                    ),
                  if (package.isCurrent) ...[
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: ConstColor.tenantIconColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        title: 'Current',
                        textSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        textColor: ConstColor.tenantIconColor,
                      ),
                    ),
                  ],
                  SizedBox(width: 8.w),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 22.sp,
                    color: selected
                        ? ConstColor.primaryColor
                        : ConstColor.bodyColor,
                  ),
                ],
              ),
              if (package.description.isNotEmpty) ...[
                SizedBox(height: 6.h),
                CustomText(
                  title: package.description,
                  textSize: 12.sp,
                  textColor: ConstColor.bodyColor,
                  maxLine: 2,
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CustomText(
                    title: package.priceLabel(yearly: isYearly),
                    textSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(width: 4.w),
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: CustomText(
                      title: package.billingLabel(yearly: isYearly),
                      textSize: 12.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                  ),
                ],
              ),
              if (package.hasTrial && package.trialDays > 0) ...[
                SizedBox(height: 6.h),
                CustomText(
                  title: '${package.trialDays}-day free trial',
                  textSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.primaryColor,
                ),
              ],
              SizedBox(height: 12.h),
              ...package.features.map(
                (feature) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        color: ConstColor.tenantIconColor,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: CustomText(
                          title: feature,
                          textSize: 13.sp,
                          textColor: ConstColor.titleColor,
                          maxLine: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
