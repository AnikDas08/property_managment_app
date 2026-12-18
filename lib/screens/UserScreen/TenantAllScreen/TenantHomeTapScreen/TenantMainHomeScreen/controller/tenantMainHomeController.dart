import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../screens/BaseScreen/NavBar/controller/navbar_controller.dart';
import '../../../../../BaseScreen/NotificationScreen/controller/notification_controller.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class TenantMainHomeController extends GetxController {
  final isLoading = false.obs;

  final RxString tenantName = ''.obs;
  final RxString tenantProfileImage = ''.obs;
  final RxString activeFlat = ''.obs;
  final RxString propertyAddress = ''.obs;
  final RxString rentAmount = ''.obs;
  final RxString rentDueDate = ''.obs;
  final RxString lastPaidInfo = ''.obs;

  final RxString pendingChargeTitle = ''.obs;
  final RxString pendingChargeDueDate = ''.obs;
  final RxString pendingChargeAmount = ''.obs;
  final RxBool hasPendingCharge = false.obs;

  final RxInt unreadNotificationsCount = 0.obs;
  final RxInt unreadAnnouncements = 0.obs;
  final RxString buildingAnnouncementTeaser = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTenantDashboard();
  }

  Future<void> fetchTenantDashboard() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantDashboard,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          // 1. Tenant info
          final tenant = data['tenant'] as Map<String, dynamic>?;
          if (tenant != null) {
            tenantName.value = (tenant['name'] ?? '').toString();
            tenantProfileImage.value =
                AppApiUrl.resolveImageUrl(tenant['profileImage']?.toString());
          }

          // 2. Unread notifications count
          // Badge comes only from GET /notifications meta.unreadCount —
          // the dashboard's unreadNotificationsCount is not used (it
          // briefly showed a wrong "9+").
          NotificationController.refreshBadge();

          // 3. Active Tenancy
          final activeTenancy = data['activeTenancy'] as Map<String, dynamic>?;
          if (activeTenancy != null) {
            activeFlat.value = (activeTenancy['flatName'] ?? '').toString();
            propertyAddress.value = (activeTenancy['propertyName'] ??
                    activeTenancy['fullAddress'] ??
                    activeTenancy['displayAddress'] ??
                    '')
                .toString();
          }

          // 4. Next Rent Due
          final nextRentDue = data['nextRentDue'] as Map<String, dynamic>?;
          if (nextRentDue != null) {
            rentAmount.value = toGbp((nextRentDue['amountFormatted'] ??
                    '£${nextRentDue['amount'] ?? 0}')
                .toString());
            rentDueDate.value = (nextRentDue['dueDateFormatted'] ?? '').toString();
            final lastPaidText = nextRentDue['lastPaidText'];
            final lastPaidAmount = nextRentDue['lastPaidAmount'];
            final lastPaidDate = nextRentDue['lastPaidDate'];
            if (lastPaidText != null) {
              lastPaidInfo.value = 'Last paid: ${toGbp(lastPaidText.toString())}';
            } else if (lastPaidAmount != null && lastPaidDate != null) {
              lastPaidInfo.value = 'Last paid: £$lastPaidAmount on $lastPaidDate';
            } else {
              lastPaidInfo.value = 'No recent payment recorded';
            }
          }

          // 5. Pending Charges
          final pendingCharges = data['pendingCharges'] as Map<String, dynamic>?;
          if (pendingCharges != null) {
            final items = pendingCharges['items'] as List<dynamic>?;
            if (items != null && items.isNotEmpty) {
              final firstItem = items.first as Map<String, dynamic>?;
              if (firstItem != null) {
                pendingChargeTitle.value = (firstItem['title'] ?? '').toString();
                pendingChargeDueDate.value =
                    (firstItem['dueDateFormatted'] ?? '').toString();
                pendingChargeAmount.value = toGbp((firstItem['amountFormatted'] ??
                        '£${firstItem['amount'] ?? 0}')
                    .toString());
                hasPendingCharge.value = true;
              }
            } else {
              hasPendingCharge.value = false;
            }
          }
        }
      }
    } catch (e) {
      errorLog("fetchTenantDashboard", e);
    } finally {
      isLoading.value = false;
    }
  }

  void onNotificationTap() {
    Get.toNamed(AppRoutes.notificationScreen);
  }

  void onOpenDrawer(BuildContext context) {
    Scaffold.of(context).openDrawer();
  }

  void onViewHomeDetails() {
    Get.toNamed(AppRoutes.tenantActiveTenancyScreen);
  }

  void onPayRent() {
    // Callback placeholder - functionality to be implemented later
  }

  void onPayPendingCharge() {
    // Callback placeholder - functionality to be implemented later
  }

  void onReportIssue() {
    Get.toNamed(AppRoutes.tenantReportIssueScreen);
  }

  void onMessageLandlord() {
    if (Get.isRegistered<NavbarController>()) {
      Get.find<NavbarController>().onTapValueChange(2); // Messages tab
    } else {
      Get.toNamed(AppRoutes.chatDetailScreen);
    }
  }

  void onPayments() {
    Get.toNamed(AppRoutes.tenantPaymentsScreen);
  }

  void onAnnouncements() {
    Get.toNamed(AppRoutes.tenantAnnouncementsScreen);
  }

  void onBuildingAnnouncementTap() {
    Get.toNamed(AppRoutes.tenantAnnouncementsScreen);
  }
}
