import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';

class SafetyAlarmItem {
  final String id;
  final String title;
  final String location;
  final String expiry;
  final String imagePath;
  final String status;

  SafetyAlarmItem({
    required this.id,
    required this.title,
    required this.location,
    required this.expiry,
    required this.imagePath,
    required this.status,
  });

  factory SafetyAlarmItem.fromJson(Map<String, dynamic> json) {
    final photo = json['alarmPhoto']?.toString();
    final imagePath = AppApiUrl.resolveImageUrl(photo);
    final expiryRaw = json['expiry']?.toString();
    final expiryFormatted = _formatDate(expiryRaw);

    return SafetyAlarmItem(
      id: json['_id']?.toString() ?? '',
      title: json['alarmName']?.toString() ?? 'Safety Alarm',
      location: json['locationInProperty']?.toString() ?? '',
      expiry: expiryFormatted.isNotEmpty ? 'Exp: $expiryFormatted' : '',
      imagePath: imagePath.isNotEmpty ? imagePath : 'assets/images/home_screen_property.png',
      status: 'Active',
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final local = dt.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class TenantSafetyAndAlarmsController extends GetxController {
  final isLoading = false.obs;
  final RxString flatId = ''.obs;
  final RxList<SafetyAlarmItem> alarms = <SafetyAlarmItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      flatId.value = Get.arguments.toString();
    }
    if (flatId.value.isNotEmpty) {
      fetchSafetyAlarms(flatId.value);
    }
  }

  Future<void> fetchSafetyAlarms(String id) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatSafetyAlarms(id),
      );

      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null) {
          alarms.value = dataList
              .map((e) => SafetyAlarmItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog("fetchSafetyAlarms", e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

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
                      color: const Color(0xFFEFF6FF),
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
