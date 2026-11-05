import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constant/const_color.dart';
import '../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../widget/text/custom_text.dart';
import 'Controller/help_support_controller.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HelpSupportController>(
      init: HelpSupportController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ConstColor.screenBackground,
          appBar: const GlobalAppBar(
            title: "Help & Support",
            showBack: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: ConstColor.primaryColor,
                        ),
                      );
                    }

                    if (controller.hasError.value) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomText(
                              title: 'Failed to load FAQs',
                              textSize: 14.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                            SizedBox(height: 12.h),
                            TextButton(
                              onPressed: controller.fetchFaqs,
                              child: CustomText(
                                title: 'Retry',
                                textSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                textColor: ConstColor.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (controller.faqList.isEmpty) {
                      return Center(
                        child: CustomText(
                          title: 'No FAQs available',
                          textSize: 14.sp,
                          textColor: ConstColor.bodyColor,
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: ConstColor.primaryColor,
                      onRefresh: controller.fetchFaqs,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 20.h,
                        ),
                        itemCount: controller.faqList.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final item = controller.faqList[index];
                          return Material(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              side: const BorderSide(
                                color: ConstColor.dividerColor,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: Colors.transparent,
                              ),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 4.h,
                                ),
                                childrenPadding: EdgeInsets.only(
                                  left: 16.w,
                                  right: 16.w,
                                  bottom: 16.h,
                                ),
                                iconColor: ConstColor.primaryColor,
                                collapsedIconColor: ConstColor.bodyColor,
                                title: CustomText(
                                  title: item.question,
                                  textSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.titleColor,
                                ),
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: CustomText(
                                      title: item.answer,
                                      textSize: 13.sp,
                                      fontWeight: FontWeight.w400,
                                      textColor: ConstColor.bodyColor,
                                      maxLine: 50,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: ConstColor.dividerColor),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        title: "Can't find an answer?",
                        textSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        textColor: ConstColor.bodyColor,
                      ),
                      SizedBox(height: 12.h),
                      CustomElevatedButton(
                        onPressed: controller.contactLandlord,
                        child: CustomText(
                          title: "Contact Landlord",
                          textColor: Colors.white,
                          textSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
