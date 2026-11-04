// lib/screens/UserScreen/LandlordAllScreen/TenantsDirectory/controller/tenants_directory_controller.dart
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../PropertiesAllScreen/Properties/controller/properties_controller.dart';
import '../../../PropertiesAllScreen/PropertyDetail/controller/property_detail_controller.dart';
import '../../../PropertiesAllScreen/PropertyDetail/model/property_detail_model.dart';
import '../model/tenant_directory_model.dart';

class TenantsDirectoryController extends GetxController {
  final RxList<TenantDirectoryModel> tenants = <TenantDirectoryModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxList<String> properties = <String>[].obs;
  final Rx<String?> selectedProperty = Rx<String?>(null);
  final RxList<String> flats = <String>[].obs;
  final Rx<String?> selectedFlat = Rx<String?>(null);
  final RxBool isLoading = false.obs;

  List<TenantDirectoryModel> get filteredTenants {
    return tenants.where((t) {
      if (selectedProperty.value != null &&
          t.propertyName != selectedProperty.value) {
        return false;
      }
      if (selectedFlat.value != null && t.unitLabel != selectedFlat.value) {
        return false;
      }
      final q = searchQuery.value.trim().toLowerCase();
      if (q.isNotEmpty) {
        final haystack =
            '${t.name} ${t.email} ${t.unitLabel} ${t.propertyName}'.toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchTenants();
  }

  Future<void> fetchTenants() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenants,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        tenants.value = list
            .whereType<Map<String, dynamic>>()
            .map(TenantDirectoryModel.fromJson)
            .where((t) => t.id.isNotEmpty || t.name.isNotEmpty)
            .toList();
        _refreshFilterOptions();
      }
    } catch (e) {
      errorLog('fetchTenants', e);
    } finally {
      isLoading.value = false;
    }
  }

  void _refreshFilterOptions() {
    properties.value = tenants
        .map((t) => t.propertyName)
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    flats.value = tenants
        .where(
          (t) =>
              selectedProperty.value == null ||
              t.propertyName == selectedProperty.value,
        )
        .map((t) => t.unitLabel)
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  void applySearch(String v) => searchQuery.value = v;

  void selectProperty(String? p) {
    selectedProperty.value = p;
    selectedFlat.value = null;
    _refreshFilterOptions();
  }

  void selectFlat(String? f) => selectedFlat.value = f;

  void openTenant(TenantDirectoryModel t) {
    final propertyController = Get.isRegistered<PropertyDetailController>()
        ? Get.find<PropertyDetailController>()
        : Get.put(PropertyDetailController());

    final propertyTenant = PropertyTenantModel(
      id: t.id,
      name: t.name,
      avatarUrl: t.avatarUrl,
      unitLabel: t.unitLabel,
      flatId: t.flatId,
      rent: t.rent,
      isActive: t.isActive,
      email: t.email,
      phone: t.phone,
      address: [
        if (t.unitLabel.isNotEmpty) t.unitLabel,
        if (t.propertyName.isNotEmpty) t.propertyName,
      ].join(', '),
      status: t.status,
      leaseStartDate: t.leaseStartDate,
      leaseEndDate: t.leaseEndDate,
      securityDeposit: t.securityDeposit,
      advanceRent: t.advanceRent,
      depositProtectionScheme: t.depositProtectionScheme,
      personalMessage: t.personalMessage,
      rawData: t.rawData,
    );

    propertyController.openTenantDetails(propertyTenant);

    final current = propertyController.selectedTenant.value;
    if (current == null) return;

    propertyController.selectedTenant.value = TenantDetailModel(
      id: current.id,
      fullName: current.fullName,
      avatarUrl: current.avatarUrl,
      isActive: current.isActive,
      unitLabel: current.unitLabel.isNotEmpty ? current.unitLabel : t.unitLabel,
      flatId: current.flatId ?? t.flatId,
      propertyName:
          t.propertyName.isNotEmpty ? t.propertyName : current.propertyName,
      dateOfBirth: current.dateOfBirth,
      nid: current.nid,
      email: current.email.isNotEmpty ? current.email : t.email,
      phone: current.phone,
      emergencyContact: current.emergencyContact,
      address: current.address,
      nidProofFileName: current.nidProofFileName,
      nidPhoto: current.nidPhoto,
      depositSummary: current.depositSummary,
      keysSummary: current.keysSummary,
      buildingInfoSummary: [
        if (t.propertyName.isNotEmpty) t.propertyName,
        if (t.unitLabel.isNotEmpty) t.unitLabel,
      ].join(' · '),
      documentsCount: current.documentsCount,
      latestNoteSummary: current.latestNoteSummary,
      latestNoteDateLabel: current.latestNoteDateLabel,
      leaseAgreement: LeaseAgreementModel(
        documentName: current.leaseAgreement.documentName,
        issuedDate: t.leaseStartDate != null
            ? PropertiesController.formatDate(t.leaseStartDate!)
            : current.leaseAgreement.issuedDate,
        landlordName: current.leaseAgreement.landlordName,
      ),
      deposit: DepositInfoModel(
        monthlyRent: t.rent,
        dueCharges: current.deposit.dueCharges,
        nextMonthLabel: current.deposit.nextMonthLabel,
        nextMonthAmount: t.rent,
        depositAmount: t.securityDeposit ?? t.rent,
        moveInDate: t.leaseStartDate != null
            ? PropertiesController.formatDate(t.leaseStartDate!)
            : current.deposit.moveInDate,
        scheme: t.depositProtectionScheme ?? current.deposit.scheme,
        leaseEndsDate: t.leaseEndDate != null
            ? PropertiesController.formatDate(t.leaseEndDate!)
            : current.deposit.leaseEndsDate,
      ),
      paymentsHistory: current.paymentsHistory,
      keySets: current.keySets,
      notes: current.notes,
      documents: current.documents,
    );
  }
}
