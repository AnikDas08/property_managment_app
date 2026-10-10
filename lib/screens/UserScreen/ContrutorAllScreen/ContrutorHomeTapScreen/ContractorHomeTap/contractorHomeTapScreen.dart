import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';
import 'package:imusa04_landlord_app/widget/GlobalAppBar/global_app_bar.dart';
import 'package:imusa04_landlord_app/widget/text/custom_text.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'controller/contractorHomeTapController.dart';

class ContractorHomeTapScreen extends GetView<ContractorHomeTapController> {
  const ContractorHomeTapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ContractorHomeTapController>()) {
      Get.put(ContractorHomeTapController());
    }

    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      drawer: _buildContractorDrawer(context),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              //=========Top Header Row=========//
              _buildTopHeaderRow(context),
              SizedBox(height: 16.h),

              //=========Next Schedule Gradient Card=========//
              _buildNextScheduleCard(),
              SizedBox(height: 16.h),

              //=========Job Status 2x2 Grid=========//
              _buildStatusCardsGrid(),
              SizedBox(height: 20.h),

              //=========Upcoming Jobs Section Header=========//
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    title: ConstString.upcomingJobs,
                    textSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                  ),
                  GestureDetector(
                    onTap: controller.onUpcomingJobsViewAll,
                    child: Row(
                      children: [
                        CustomText(
                          title: ConstString.viewAll,
                          textSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.primaryColor,
                        ),
                        SizedBox(width: 2.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14.sp,
                          color: ConstColor.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),

              //=========Upcoming Jobs Cards List=========//
              ...controller.upcomingJobs.map(
                (job) => Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _UpcomingJobCardTile(
                    job: job,
                    onTap: () => controller.onUpcomingJobTap(job),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //=========Top Header Row=========//
  Widget _buildTopHeaderRow(BuildContext context) {
    return Row(
      children: [
        Builder(
          builder: (scaffoldContext) => IconButton(
            icon: Icon(
              Icons.menu_rounded,
              color: ConstColor.titleColor,
              size: 24.sp,
            ),
            onPressed: () => controller.onOpenDrawer(scaffoldContext),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: const AppImage(
            path: 'assets/images/home_screen_property.png',
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                title: ConstString.goodEvening,
                textSize: 12.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
              CustomText(
                title: controller.contractorName.value,
                textSize: 16.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
            ],
          ),
        ),
        AppBarBell(
          onTap: controller.onNotificationTap,
          badgeCount: 0,
        ),
      ],
    );
  }

  //=========Next Schedule Gradient Card=========//
  Widget _buildNextScheduleCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0438C9),
            Color(0xFF2563EB),
            Color(0xFF3B82F6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withAlpha(60),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10.w,
            bottom: -10.h,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset(
                'assets/images/home_screen_property.png',
                width: 120.w,
                height: 100.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13.sp,
                        color: Colors.white.withAlpha(200),
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: ConstString.nextScheduleUpper,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white.withAlpha(200),
                        letterSpacing: 0.8,
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(45),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 12.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          title: controller.nextScheduleDateTag.value,
                          textSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              CustomText(
                title: controller.nextScheduleTime.value,
                textSize: 24.sp,
                fontWeight: FontWeight.w800,
                textColor: Colors.white,
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14.sp,
                    color: Colors.white.withAlpha(230),
                  ),
                  SizedBox(width: 4.w),
                  CustomText(
                    title: controller.nextScheduleAddress.value,
                    textSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    textColor: Colors.white.withAlpha(230),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: controller.onViewDetails,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(45),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.white.withAlpha(80),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: ConstString.viewDetails,
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16.sp,
                        color: Colors.white,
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

  //=========Job Status 2x2 Grid=========//
  Widget _buildStatusCardsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatusCardItem(
                icon: Icons.access_time_rounded,
                iconBg: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFD97706),
                count: '${controller.pendingReviewCount.value}',
                title: ConstString.pendingReview,
                subtitle: ConstString.needsAction,
                onTap: () => controller.onStatusCardTap('Pending'),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _StatusCardItem(
                icon: Icons.work_outline_rounded,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: ConstColor.primaryColor,
                count: '${controller.scheduledJobsCount.value}',
                title: ConstString.scheduledJobs,
                subtitle: '2 new',
                onTap: () => controller.onStatusCardTap('Scheduled'),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _StatusCardItem(
                icon: Icons.build_outlined,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: ConstColor.primaryColor,
                count: '${controller.inProgressCount.value}',
                title: ConstString.inProgress,
                subtitle: ConstString.activeNow,
                onTap: () => controller.onStatusCardTap('In Progress'),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _StatusCardItem(
                icon: Icons.check_circle_outline_rounded,
                iconBg: const Color(0xFFDCFCE7),
                iconColor: const Color(0xFF16A34A),
                count: '${controller.completedCount.value}',
                title: ConstString.completed,
                subtitle: ConstString.thisMonthLabel,
                onTap: () => controller.onStatusCardTap('Completed'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  //=========Contractor Drawer Structure=========//
  Widget _buildContractorDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: ConstColor.primaryColor,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: const AppImage(
                  path: 'assets/images/home_screen_property.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            accountName: CustomText(
              title: controller.contractorName.value,
              textSize: 16.sp,
              fontWeight: FontWeight.w700,
              textColor: Colors.white,
            ),
            accountEmail: CustomText(
              title: ConstString.contractorRole,
              textSize: 12.sp,
              fontWeight: FontWeight.w400,
              textColor: Colors.white.withAlpha(200),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.work_outline_rounded,
              color: ConstColor.primaryColor,
              size: 22.sp,
            ),
            title: CustomText(
              title: ConstString.jobs,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.titleColor,
            ),
            onTap: () {
              Navigator.pop(context);
              controller.onStatusCardTap('All');
            },
          ),
          const Divider(color: ConstColor.dividerColor),
          const Spacer(),
          ListTile(
            leading: Icon(
              Icons.logout_rounded,
              color: ConstColor.errorColor,
              size: 22.sp,
            ),
            title: CustomText(
              title: ConstString.logOut,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
              textColor: ConstColor.errorColor,
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

class _StatusCardItem extends StatelessWidget {
  const _StatusCardItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.count,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String count;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 8.r,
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
                Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 18.sp,
                    color: iconColor,
                  ),
                ),
                CustomText(
                  title: count,
                  textSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  textColor: ConstColor.titleColor,
                ),
                Container(
                  width: 24.r,
                  height: 24.r,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 16.sp,
                    color: ConstColor.bodyColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            CustomText(
              title: title,
              textSize: 13.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
              maxLine: 1,
            ),
            SizedBox(height: 2.h),
            CustomText(
              title: subtitle,
              textSize: 11.sp,
              fontWeight: FontWeight.w400,
              textColor: ConstColor.bodyColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingJobCardTile extends StatelessWidget {
  const _UpcomingJobCardTile({
    required this.job,
    required this.onTap,
  });

  final ContractorJobModel job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AppImage(
                path: job.mediaUrls.isNotEmpty
                    ? job.mediaUrls.first
                    : 'assets/images/home_screen_property.png',
                width: 54.r,
                height: 54.r,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: job.title,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    textColor: ConstColor.titleColor,
                    maxLine: 1,
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 12.sp,
                        color: ConstColor.bodyColor,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: CustomText(
                          title: job.address,
                          textSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          textColor: ConstColor.bodyColor,
                          maxLine: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12.sp,
                        color: ConstColor.bodyColor,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: job.dateTimeLabel,
                        textSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: CustomText(
                title: ConstString.scheduled,
                textSize: 10.sp,
                fontWeight: FontWeight.w600,
                textColor: ConstColor.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
