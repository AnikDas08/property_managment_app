import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/CustomDateField/custom_date_field.dart';
import '../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/finance_controller.dart';
import 'model/finance_reference_model.dart';
import 'model/transaction_model.dart';
import 'widget/finance_summary_stat.dart';

class RecordPaymentSelectScreen extends GetView<FinanceController> {
  const RecordPaymentSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: ConstString.recordPayment),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingRecordPayment.value &&
              controller.recordPaymentGrouped.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: ConstColor.primaryColor),
            );
          }

          final grouped = controller.recordPaymentGrouped.isNotEmpty
              ? controller.recordPaymentGrouped
              : controller.outstandingByProperty;
          final outstandingTotal = controller.recordPaymentGrouped.isNotEmpty
              ? controller.recordPaymentOutstandingTotal.value
              : controller.totalOutstandingAmount;
          final dueCount = controller.recordPaymentGrouped.isNotEmpty
              ? controller.recordPaymentDueCount.value
              : controller.outstandingTenantCount;
          final selectedCount = controller.selectedPaymentIds.length;
          final isSubmitting = controller.isSubmittingPayment.value;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: ConstColor.dividerColor),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FinanceSummaryStat(
                        label: ConstString.selected,
                        value:
                            '£${controller.selectedPaymentTotal.toStringAsFixed(0)}',
                        color: ConstColor.tenantIconColor,
                      ),
                    ),
                    Expanded(
                      child: FinanceSummaryStat(
                        label: ConstString.outstanding,
                        value: '£${outstandingTotal.toStringAsFixed(0)}',
                        color: ConstColor.contractorIconColor,
                      ),
                    ),
                    Expanded(
                      child: FinanceSummaryStat(
                        label: ConstString.due,
                        value:
                            '$selectedCount ${ConstString.ofPrefix} $dueCount',
                        color: ConstColor.titleColor,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: ConstColor.primaryColor,
                  onRefresh: controller.fetchRecordPaymentData,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: ConstString.selectPayments,
                            textSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          GestureDetector(
                            onTap: selectedCount == dueCount && dueCount > 0
                                ? controller.clearPaymentSelection
                                : controller.selectAllOutstandingForPayment,
                            child: CustomText(
                              title: ConstString.all,
                              textSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              textColor: ConstColor.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      if (grouped.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.h),
                          child: Center(
                            child: CustomText(
                              title: 'No outstanding payments',
                              textSize: 14.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                          ),
                        )
                      else
                        ...grouped.entries.expand((entry) {
                          final dueLabel = controller
                                  .recordPaymentDueLabels[entry.key] ??
                              '${entry.value.length} ${ConstString.dueLower}';
                          return [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CustomText(
                                    title: entry.key,
                                    textSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    textColor: ConstColor.titleColor,
                                  ),
                                  CustomText(
                                    title: dueLabel,
                                    textSize: 11.sp,
                                    textColor: ConstColor.bodyColor,
                                  ),
                                ],
                              ),
                            ),
                            ...entry.value.map(
                              (t) => Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: _PaymentSelectTile(
                                  data: t,
                                  isSelected: controller.selectedPaymentIds
                                      .contains(t.id),
                                  onTap: () =>
                                      controller.togglePaymentSelection(t.id),
                                ),
                              ),
                            ),
                          ];
                        }),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomDateField(
                              label: ConstString.paymentReceivedOn,
                              date: controller.paymentReceivedOn.value,
                              backgroundColor: Colors.white,
                              onDateChanged: (d) =>
                                  controller.paymentReceivedOn.value = d,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: CustomDropdownField<PaymentMethod>(
                              label: ConstString.paymentMethod,
                              value: controller.paymentMethod.value,
                              hintText: ConstString.paymentMethod,
                              backgroundColor: Colors.white,
                              items: PaymentMethod.values
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: CustomText(
                                        title: m.label,
                                        textSize: 14.sp,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (m) {
                                if (m != null) {
                                  controller.paymentMethod.value = m;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      CustomTextFormField(
                        fromTitle: ConstString.referenceOptional,
                        textController: controller.paymentReferenceController,
                        backgroundColor: Colors.white,
                        hintText: CustomText(
                          title: ConstString.referenceHint,
                          textColor: ConstColor.bodyColor,
                          textSize: 14.sp,
                        ),
                      ),
                      CustomTextFormField(
                        fromTitle: ConstString.notesOptional,
                        textController: controller.paymentNotesController,
                        backgroundColor: Colors.white,
                        hintText: CustomText(
                          title: ConstString.paymentNotesHint,
                          textColor: ConstColor.bodyColor,
                          textSize: 14.sp,
                        ),
                        maxLine: 3,
                        minLines: 3,
                      ),
                      Row(
                        children: [
                          Checkbox(
                            value: controller.receiptSentToTenant.value,
                            onChanged: (v) => controller
                                .receiptSentToTenant.value = v ?? false,
                            activeColor: ConstColor.primaryColor,
                          ),
                          CustomText(
                            title: ConstString.receiptSentToTenant,
                            textSize: 13.sp,
                            textColor: ConstColor.titleColor,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      CustomElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : controller.submitRecordPayment,
                        child: isSubmitting
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : CustomText(
                                title: ConstString.recordPayment,
                                textColor: Colors.white,
                                textSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _PaymentSelectTile extends StatelessWidget {
  const _PaymentSelectTile({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });
  final TransactionModel data;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: isSelected
              ? ConstColor.primaryColor.withAlpha(12)
              : Colors.white,
          border: Border.all(
            color: isSelected
                ? ConstColor.primaryColor.withAlpha(180)
                : ConstColor.dividerColor,
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: data.tenantName,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  CustomText(
                    title:
                        '${data.unitLabel} · ${data.typeLabel} · ${data.dueDateLabel}',
                    textSize: 11.sp,
                    textColor: ConstColor.bodyColor,
                    maxLine: 1,
                  ),
                  if (data.status == TransactionStatus.overdue)
                    CustomText(
                      title: data.extraNoteLabel ?? '',
                      textSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.errorColor,
                    ),
                ],
              ),
            ),
            CustomText(
              title: '£${data.amount.toStringAsFixed(0)}',
              textSize: 14.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
            SizedBox(width: 8.w),
            Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
              activeColor: ConstColor.primaryColor,
              side: BorderSide(color: ConstColor.dividerColor, width: 1.2.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.r),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}
