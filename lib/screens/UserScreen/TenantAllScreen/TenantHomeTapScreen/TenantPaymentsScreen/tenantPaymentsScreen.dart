import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/CustomElevatedButton/custom_elevated_button.dart';
import 'package:imusa04_landlord_app/widget/CustomSegmentedToggle/custom_segmented_toggle.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'controller/tenantPaymentsController.dart';

class TenantPaymentsScreen extends GetView<TenantPaymentsController> {
  const TenantPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TenantPaymentsController>()) {
      Get.put(TenantPaymentsController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.transactionHistory,
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => await controller.fetchTransactions(),
          child: Obx(
            () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                //=========Rent Balance Outstanding Card=========//
                _buildBalanceCard(),
                SizedBox(height: 16.h),

                //=========Category Tabs=========//
                CustomSegmentedToggle(
                  selectedIndex: controller.selectedTab.value,
                  onChanged: controller.onTabChanged,
                  selectedBgColor: const Color(0xFFEFF6FF),
                  selectedTextColor: ConstColor.primaryColor,
                  selectedBorderColor: const Color(0xFFBFDBFE),
                  unselectedBgColor: Colors.white,
                  unselectedTextColor: ConstColor.titleColor,
                  unselectedBorderColor: const Color(0xFFE2E8F0),
                  options: const [
                    SegmentedOption(label: ConstString.rentLabel),
                    SegmentedOption(label: ConstString.extraCharges),
                    SegmentedOption(label: ConstString.maintenance),
                  ],
                ),
                SizedBox(height: 16.h),

                //=========Transaction History List Card=========//
                controller.isLoading.value
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : _buildTransactionListCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: ConstString.rentBalanceUpper,
                textSize: 11.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.bodyColor,
                letterSpacing: 0.5,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: controller.hasOutstanding.value
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: CustomText(
                  title: controller.billOutstandingLabel.value,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  textColor: controller.hasOutstanding.value
                      ? const Color(0xFFD97706)
                      : const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          CustomText(
            title: controller.rentBalance.value,
            textSize: 28.sp,
            fontWeight: FontWeight.w800,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 13.sp,
                color: ConstColor.bodyColor,
              ),
              SizedBox(width: 4.w),
              CustomText(
                title: controller.hasOutstanding.value
                    ? '${ConstString.nextPaymentDuePrefix} ${controller.nextPaymentDueDate.value}'
                    : controller.nextPaymentDueDate.value,
                textSize: 12.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
            ],
          ),
          if (controller.hasOutstanding.value) ...[
            SizedBox(height: 16.h),
            CustomElevatedButton(
              height: 46,
              color: ConstColor.primaryColor,
              buttonBorderRadius: 12,
              icon: Icon(
                Icons.credit_card_rounded,
                color: Colors.white,
                size: 18.sp,
              ),
              onPressed: controller.onPayNow,
              child: CustomText(
                title: 'Pay ${controller.rentBalance.value} now',
                textSize: 14.sp,
                fontWeight: FontWeight.w600,
                textColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransactionListCard() {
    final records = controller.records;

    if (records.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Center(
          child: CustomText(
            title: ConstString.noRecordsYet,
            textSize: 14.sp,
            fontWeight: FontWeight.w500,
            textColor: ConstColor.bodyColor,
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: records.length,
        separatorBuilder: (context, index) => const Divider(
          color: Color(0xFFF1F5F9),
          height: 1,
        ),
        itemBuilder: (context, index) {
          final record = records[index];
          return ListTile(
            onTap: () => controller.onRecordTap(record),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            leading: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: record.isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                record.isPaid ? Icons.check_rounded : Icons.access_time_rounded,
                color: record.isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                size: 20.sp,
              ),
            ),
            title: CustomText(
              title: record.title,
              textSize: 14.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),
                CustomText(
                  title: record.subtitle,
                  textSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                  maxLine: 1,
                ),
                SizedBox(height: 2.h),
                CustomText(
                  title: record.dateAndCategory,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                  maxLine: 1,
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  title: record.amount,
                  textSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 2.h),
                CustomText(
                  title: record.statusLabel,
                  textSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  textColor: record.isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
