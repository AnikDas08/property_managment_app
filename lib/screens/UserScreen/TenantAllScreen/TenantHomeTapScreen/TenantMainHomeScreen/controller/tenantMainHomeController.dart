import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/BaseScreen/NavBar/controller/navbar_controller.dart';

class TenantMainHomeController extends GetxController {
  final RxString tenantName = 'Sarah 👋'.obs;
  final RxString activeFlat = 'Flat 2A'.obs;
  final RxString propertyAddress = '12 Park Lane'.obs;
  final RxString rentAmount = '£2,450'.obs;
  final RxString rentDueDate = 'Due Jul 1, 2026'.obs;
  final RxString lastPaidInfo = 'Last paid: £2,450 on May 2, 2026'.obs;

  final RxString pendingChargeTitle = 'Kitchen sink repair share'.obs;
  final RxString pendingChargeDueDate = 'Due Jul 20, 2026'.obs;
  final RxString pendingChargeAmount = '£85'.obs;

  final RxInt unreadAnnouncements = 2.obs;
  final RxString buildingAnnouncementTeaser =
      'Annual Boiler Service Next Week — Heating Co. will access units on Mon 28 Jul, 9–11am. Please ensure someo...'.obs;

  void onNotificationTap() {
    Get.toNamed(AppRoutes.notificationScreen);
    // Empty for now as requested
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
