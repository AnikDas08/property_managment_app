import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/CustomStatusChip/custom_status_chip.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'Controller/reviews_controller.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReviewsController());

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(
        title: "Reviews",
        showBack: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.fetchMyReviews,
          color: ConstColor.primaryColor,
          backgroundColor: Colors.white,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final summary = controller.summary.value;
            final reviewsList = controller.reviews;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCard(summary),
                  SizedBox(height: 24.h),
                  CustomText(
                    title: "Recent Feedback",
                    textSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 12.h),
                  if (reviewsList.isNotEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: reviewsList.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        return _buildReviewCard(reviewsList[index]);
                      },
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Center(
                        child: CustomText(
                          title: "No reviews yet.",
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

  Widget _buildSummaryCard(ReviewSummary summary) {
    final double avg = summary.averageRating;
    final String avgText = avg > 0 ? avg.toStringAsFixed(1) : "0.0";
    final int total = summary.totalReviews;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                CustomText(
                  title: avgText,
                  textSize: 32.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (index) => Icon(
                      Icons.star_rounded,
                      color: index < avg.round() ? Colors.amber : ConstColor.dividerColor,
                      size: 16.sp,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                CustomText(
                  title: "$total ${total == 1 ? 'review' : 'reviews'}",
                  textSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  textColor: ConstColor.bodyColor,
                ),
              ],
            ),
          ),
          SizedBox(width: 20.w),
          Expanded(
            flex: 3,
            child: Column(
              children: List.generate(5, (index) {
                final int star = 5 - index;
                final int count = summary.ratingDistribution[star] ?? 0;
                final double percent = total > 0 ? count / total : 0.0;
                return _buildRatingBar(star, percent, count);
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(int star, double percent, int count) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          CustomText(
            title: "$star",
            textSize: 11.sp,
            fontWeight: FontWeight.w600,
            textColor: ConstColor.titleColor,
          ),
          SizedBox(width: 4.w),
          Icon(Icons.star_rounded, color: Colors.amber, size: 12.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: ConstColor.dividerColor,
              color: Colors.amber,
              minHeight: 6.h,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 16.w,
            child: CustomText(
              title: "$count",
              textSize: 11.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewItem review) {
    final isLandlord = review.role.toLowerCase() == "landlord";
    final badgeColor = isLandlord ? Colors.orange : ConstColor.bodyColor;
    final badgeBg = isLandlord ? Colors.orange.withValues(alpha: 0.1) : ConstColor.dividerColor.withValues(alpha: 0.5);
    final String resolvedImg = AppApiUrl.resolveImageUrl(review.profileImage);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ConstColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (resolvedImg.isNotEmpty)
                ClipOval(
                  child: AppImage(
                    path: resolvedImg,
                    width: 36.w,
                    height: 36.w,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: ConstColor.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: CustomText(
                      title: review.initials,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.primaryColor,
                    ),
                  ),
                ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CustomText(
                            title: review.name,
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.titleColor,
                            maxLine: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        CustomStatusChip(
                          label: review.role,
                          color: badgeColor,
                          backgroundColor: badgeBg,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      title: review.issueTitle,
                      textSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      textColor: ConstColor.bodyColor,
                      maxLine: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              CustomText(
                title: review.timeAgo,
                textSize: 11.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                Icons.star_rounded,
                color: index < review.stars ? Colors.amber : ConstColor.dividerColor,
                size: 16.sp,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          CustomText(
            title: review.description,
            textSize: 13.sp,
            fontWeight: FontWeight.w400,
            textColor: ConstColor.titleColor,
            maxLine: 10,
          ),
        ],
      ),
    );
  }
}
