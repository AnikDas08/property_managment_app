import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';

class TenantActiveTenancyController extends GetxController {
  final RxString propertyTitle = 'Flat 2A · 12 Park Lane'.obs;
  final RxString propertyLocation = 'London, SW1A 1AA'.obs;
  final RxString leaseType = ConstString.soloLeaseUpper.obs;

  final RxString flatLayoutDetail = '3 Beds · 2 Baths · 1,050 sq ft'.obs;
  final RxString furnishingDetail = 'Furnished'.obs;
  final RxString monthlyRentDetail = '£2,450 /month'.obs;
  final RxString tenancyPeriodDetail = '15 Jan 2024 – 14 Jan 2027'.obs;
  final RxString tenancyDepositDetail = '£2,450'.obs;

  void onHouseRulesTap() {
    Get.toNamed(AppRoutes.tenantHouseRulesScreen);
  }

  void onDocumentsTap() {
    Get.toNamed(AppRoutes.tenantDocumentsScreen);
  }

  void onInventoryTap() {
    Get.toNamed(AppRoutes.tenantInventoryListScreen);
  }

  void onSafetyAlarmsTap() {
    Get.toNamed(AppRoutes.tenantSafetyAndAlarmsScreen);
  }

  void onServicesMetersTap() {
    Get.toNamed(AppRoutes.tenantServicesMetersScreen);
  }

  void onGalleryTap() {
    Get.toNamed(AppRoutes.tenantGalleryScreen);
  }
}
