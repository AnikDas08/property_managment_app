import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/CustomIconBadge/custom_icon_badge.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'Controller/landlord_transaction_history_controller.dart';

class LandlordTransactionHistoryScreen extends StatelessWidget {
  const LandlordTransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LandlordTransactionHistoryController>(
      init: LandlordTransactionHistoryController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Transaction History",
            showBack: true,
          ),
          body: SafeArea(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: controller.transactions.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final transaction = controller.transactions[index];
                final isPaid = transaction.status == "Paid";

                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconBadge(
                        icon: isPaid ? Icons.check_rounded : Icons.error_outline_rounded,
                        iconColor: isPaid ? ConstColor.tenantIconColor : ConstColor.errorColor,
                        backgroundColor: isPaid ? ConstColor.tenantIconBg : ConstColor.errorBg,
                        size: 40,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: transaction.name,
                              textSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.titleColor,
                            ),
                            SizedBox(height: 4.h),
                            CustomText(
                              title: transaction.addressAndDate,
                              textSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              textColor: ConstColor.bodyColor,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CustomText(
                            title: transaction.amount,
                            textSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                          ),
                          SizedBox(height: 4.h),
                          CustomText(
                            title: transaction.status,
                            textSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            textColor: isPaid ? ConstColor.tenantIconColor : ConstColor.errorColor,
                          ),
                        ],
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
