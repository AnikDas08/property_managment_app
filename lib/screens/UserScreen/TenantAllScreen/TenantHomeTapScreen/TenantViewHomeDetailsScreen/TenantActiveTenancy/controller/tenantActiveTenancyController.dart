import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class TenantActiveTenancyController extends GetxController {
  final isLoading = false.obs;

  // Stored IDs for navigation to child screens
  final RxString propertyId = ''.obs;
  final RxString flatId = ''.obs;
  final RxString tenancyId = ''.obs;

  // Display observables
  final RxString propertyTitle = ''.obs;
  final RxString propertyLocation = ''.obs;
  final RxString leaseType = 'Solo Lease'.obs;
  final RxString propertyImageUrl = ''.obs;

  final RxString flatLayoutDetail = ''.obs;
  final RxString furnishingDetail = 'Furnished'.obs;
  final RxString monthlyRentDetail = ''.obs;
  final RxString tenancyPeriodDetail = ''.obs;
  final RxString tenancyDepositDetail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTenancyDetails();
  }

  Future<void> fetchTenancyDetails() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantMyTenancy,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          tenancyId.value = data['_id']?.toString() ?? '';

          // Property info
          final property = data['property'] as Map<String, dynamic>?;
          if (property != null) {
            propertyId.value = property['_id']?.toString() ?? '';
            final propName = property['propertyName']?.toString() ?? 'Property';
            final street = property['streetAddress']?.toString() ?? '';
            final postCode = property['postCode']?.toString() ?? '';
            propertyLocation.value = [street, postCode].where((s) => s.isNotEmpty).join(', ');

            // Photos
            final photos = property['propertyPhotos'] as List<dynamic>?;
            if (photos != null && photos.isNotEmpty) {
              propertyImageUrl.value = AppApiUrl.resolveImageUrl(photos.first.toString());
            }

            // Flat info
            final flat = data['flat'] as Map<String, dynamic>?;
            if (flat != null) {
              flatId.value = flat['_id']?.toString() ?? '';
              final unitName = flat['unitName']?.toString() ?? 'Flat';
              propertyTitle.value = '$unitName · $propName';

              final beds = flat['beds']?.toString() ?? '0';
              final baths = flat['baths']?.toString() ?? '0';
              flatLayoutDetail.value = '$beds Beds · $baths Baths';

              final rent = flat['rentPerMonth'] ?? data['rentAmount'] ?? 0;
              monthlyRentDetail.value = '\$$rent /month';
            } else {
              propertyTitle.value = propName;
            }
          }

          // Lease / Tenancy details
          final deposit = data['securityDeposit'] ?? data['advanceRent'] ?? 0;
          tenancyDepositDetail.value = '\$$deposit';

          final scheme = data['depositProtectionScheme']?.toString() ?? '';
          if (scheme.isNotEmpty) {
            leaseType.value = scheme.replaceAll('_', ' ').capitalizeFirst ?? 'Solo Lease';
          }

          final start = data['leaseStartDate']?.toString();
          final end = data['leaseEndDate']?.toString();
          final startFormatted = _formatDate(start);
          final endFormatted = _formatDate(end);
          if (startFormatted.isNotEmpty && endFormatted.isNotEmpty) {
            tenancyPeriodDetail.value = '$startFormatted – $endFormatted';
          }
        }
      }
    } catch (e) {
      errorLog("fetchTenancyDetails", e);
    } finally {
      isLoading.value = false;
    }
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

  void onHouseRulesTap() {
    Get.toNamed(AppRoutes.tenantHouseRulesScreen, arguments: propertyId.value);
  }

  void onDocumentsTap() {
    Get.toNamed(AppRoutes.tenantDocumentsScreen, arguments: {
      'propertyId': propertyId.value,
      'flatId': flatId.value,
    });
  }

  void onComplianceTap() {
    Get.toNamed(AppRoutes.tenantComplianceScreen, arguments: propertyId.value);
  }

  void onBinsTap() {
    Get.toNamed(AppRoutes.tenantBinsScreen, arguments: propertyId.value);
  }

  void onInventoryTap() {
    Get.toNamed(AppRoutes.tenantInventoryListScreen, arguments: flatId.value);
  }

  void onSafetyAlarmsTap() {
    Get.toNamed(AppRoutes.tenantSafetyAndAlarmsScreen, arguments: flatId.value);
  }

  void onServicesMetersTap() {
    Get.toNamed(AppRoutes.tenantServicesMetersScreen, arguments: flatId.value);
  }

  void onGalleryTap() {
    Get.toNamed(AppRoutes.tenantGalleryScreen, arguments: {
      'propertyId': propertyId.value,
      'flatId': flatId.value,
    });
  }
}
