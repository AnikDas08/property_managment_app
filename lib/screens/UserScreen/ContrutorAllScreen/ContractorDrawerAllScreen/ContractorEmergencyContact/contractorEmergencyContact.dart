import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import '../../../../../constant/const_color.dart';
import '../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../widget/ProfileAvatar/profile_avatar.dart';
import '../../../../../widget/text/custom_text.dart';
import 'controller/contractorEmergencyContactController.dart';

class ContractorEmergencyContact extends StatelessWidget {
  const ContractorEmergencyContact({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ContractorEmergencyContactController());
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(
        title: "Emergency Contact",
        showBack: true,
      ),
      body: SafeArea(
        child: Obx(
          () {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.contacts.isEmpty) {
              return Center(
                child: CustomText(
                  title: "No emergency contacts found",
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              itemCount: controller.contacts.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final item = controller.contacts[index];
                final displayPhone = item.emergencyContact.isNotEmpty
                    ? item.emergencyContact
                    : item.phone;

                return Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: ConstColor.dividerColor),
                  ),
                  child: Row(
                    children: [
                      ProfileAvatar(
                        url: item.profileImage,
                        name: item.name,
                        size: 52,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: item.name,
                              textSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                              maxLine: 1,
                            ),
                            SizedBox(height: 4.h),
                            CustomText(
                              title: displayPhone.isNotEmpty ? displayPhone : "Not provided",
                              textSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              textColor: ConstColor.bodyColor,
                              maxLine: 1,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      OutlinedButton.icon(
                        onPressed: () => controller.onCallTap(item),
                        icon: Icon(
                          Icons.call_outlined,
                          size: 16.sp,
                          color: ConstColor.primaryColor,
                        ),
                        label: CustomText(
                          title: ConstString.call,
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.titleColor,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: ConstColor.dividerColor),
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}