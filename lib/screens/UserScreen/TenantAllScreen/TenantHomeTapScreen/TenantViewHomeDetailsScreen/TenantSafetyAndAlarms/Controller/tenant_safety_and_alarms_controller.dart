import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../widget/AppImage/app_image.dart';

class SafetyAlarmItem {
  final String title;
  final String location;
  final String expiry;
  final String imagePath;
  final String status;

  SafetyAlarmItem({
    required this.title,
    required this.location,
    required this.expiry,
    required this.imagePath,
    required this.status,
  });
}

class TenantSafetyAndAlarmsController extends GetxController {
  final List<SafetyAlarmItem> alarms = [
    SafetyAlarmItem(
      title: "Smoke Alarm",
      location: "Hallway / Landing",
      expiry: "Exp: 15 Jan 2026",
      imagePath: 'assets/images/home_screen_property.png',
      status: "Active",
    ),
    SafetyAlarmItem(
      title: "Heat Alarm",
      location: "Kitchen Ceiling",
      expiry: "Exp: 15 Jan 2026",
      imagePath: 'assets/images/home_screen_property.png',
      status: "Active",
    ),
    SafetyAlarmItem(
      title: "CO Alarm",
      location: "Boiler Room / Bedroom",
      expiry: "Exp: 15 Jan 2026",
      imagePath: 'assets/images/home_screen_property.png',
      status: "Active",
    ),
  ];

  void showAlarmPopup(SafetyAlarmItem item) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF), // Light blue
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.notifications_none_rounded, color: const Color(0xFF2563EB), size: 20.sp),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                        ),
                        Text(
                          "Safety Alarm Details",
                          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w400, color: const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close_rounded, size: 16.sp, color: const Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: AppImage(
                      path: item.imagePath,
                      height: 140.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified, color: const Color(0xFF10B981), size: 12.sp),
                          SizedBox(width: 4.w),
                          Text(
                            "Compliance Verified",
                            style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _buildDetailRow("Location", item.location),
              Divider(height: 24.h, color: const Color(0xFFE2E8F0)),
              _buildDetailRow("Expiry / Test Due", item.expiry.replaceAll("Exp: ", "")),
              Divider(height: 24.h, color: const Color(0xFFE2E8F0)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Status", style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(fontSize: 11.sp, color: const Color(0xFF10B981), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontSize: 12.sp, color: const Color(0xFF0F172A), fontWeight: FontWeight.w600)),
      ],
    );
  }
}
