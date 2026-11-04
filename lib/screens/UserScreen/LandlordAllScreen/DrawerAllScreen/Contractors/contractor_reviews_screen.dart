// lib/screens/UserScreen/LandlordAllScreen/Contractors/contractor_reviews_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../constant/const_string.dart';
import '../../../../../widget/AppImage/app_image.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/contractors_controller.dart';

class ContractorReviewsScreen extends GetView<ContractorsController> {
  const ContractorReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: ConstString.reviewsLabel),
      body: Obx(() {
        final c = controller.selectedContractor.value;
        if (c == null) return const SizedBox.shrink();

        if (controller.isLoadingReviews.value &&
            controller.contractorReviews.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: ConstColor.primaryColor),
          );
        }

        final avg = controller.reviewAverage.value > 0
            ? controller.reviewAverage.value
            : (c.rating ?? 0);
        final total = controller.reviewTotal.value > 0
            ? controller.reviewTotal.value
            : controller.contractorReviews.length;
        final reviews = controller.contractorReviews;

        return RefreshIndicator(
          color: ConstColor.primaryColor,
          onRefresh: () => controller.fetchContractorReviews(c.id),
          child: ListView(
            padding: EdgeInsets.all(16.r),
            children: [
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star_rounded, size: 28.sp, color: Colors.amber),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          title: avg % 1 == 0
                              ? avg.toStringAsFixed(0)
                              : avg.toStringAsFixed(1),
                          textSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                        ),
                        CustomText(
                          title: '$total ${total == 1 ? 'review' : 'reviews'}',
                          textSize: 12.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      ],
                    ),
                    const Spacer(),
                    CustomText(
                      title: ConstString.averageLabel,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.bodyColor,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              CustomText(
                title: '${ConstString.verifiedReviews} ($total)',
                textSize: 12.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.bodyColor,
                letterSpacing: 0.4,
              ),
              SizedBox(height: 10.h),
              if (reviews.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child: Center(
                    child: CustomText(
                      title: 'No reviews yet',
                      textSize: 14.sp,
                      textColor: ConstColor.bodyColor,
                    ),
                  ),
                )
              else
                ...reviews.map(
                  (r) => Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: ConstColor.titleColor.withAlpha(30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18.r),
                                child: AppImage(
                                  url: r.reviewerImage,
                                  width: 36.r,
                                  height: 36.r,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      title: r.reviewerName,
                                      textSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                      textColor: ConstColor.titleColor,
                                    ),
                                    if (r.dateLabel.isNotEmpty)
                                      CustomText(
                                        title: r.dateLabel,
                                        textSize: 10.sp,
                                        textColor: ConstColor.bodyColor,
                                      ),
                                  ],
                                ),
                              ),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < r.rating.round()
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 14.sp,
                                    color: Colors.amber,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (r.comment.isNotEmpty) ...[
                            SizedBox(height: 8.h),
                            CustomText(
                              title: r.comment,
                              textSize: 12.sp,
                              textColor: ConstColor.titleColor,
                              maxLine: 8,
                            ),
                          ],
                          SizedBox(height: 8.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(8.r),
                            decoration: BoxDecoration(
                              color: ConstColor.screenBackground,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (r.jobId.isNotEmpty)
                                  CustomText(
                                    title: r.jobId,
                                    textSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                    textColor: ConstColor.primaryColor,
                                  ),
                                CustomText(
                                  title: r.jobLabel,
                                  textSize: 11.sp,
                                  textColor: ConstColor.bodyColor,
                                  maxLine: 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
