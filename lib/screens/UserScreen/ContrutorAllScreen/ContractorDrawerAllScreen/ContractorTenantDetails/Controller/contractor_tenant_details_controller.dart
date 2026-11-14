import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../utils/phone_dialer.dart';
import '../../ContractorTenantList/Controller/contractor_tenant_list_controller.dart';

class ContractorTenantDetailsController extends GetxController {
  final RxBool isLoading = false.obs;
  late Rx<ContractorTenantItem> tenant;

  @override
  void onInit() {
    super.onInit();

    tenant = ContractorTenantItem(
      id: '',
      tenantId: '',
      name: 'Tenant',
      role: 'Tenant',
      email: '',
      phone: '',
      propertyName: '',
      unitName: '',
      address: '',
      rentAmount: '',
      leaseStartDate: '',
      leaseEndDate: '',
      landlordName: '',
      landlordPhone: '',
      landlordEmail: '',
      status: 'active',
    ).obs;

    if (Get.arguments != null) {
      if (Get.arguments is ContractorTenantItem) {
        tenant.value = Get.arguments as ContractorTenantItem;
        if (tenant.value.id.isNotEmpty) {
          fetchTenantDetails(tenant.value.id);
        }
      } else if (Get.arguments is String) {
        final id = Get.arguments as String;
        if (id.isNotEmpty) {
          fetchTenantDetails(id);
        }
      } else if (Get.arguments is Map) {
        final map = Get.arguments as Map;
        final id = map['id']?.toString() ?? map['_id']?.toString() ?? '';
        if (id.isNotEmpty) {
          fetchTenantDetails(id);
        }
      }
    }
  }

  Future<void> fetchTenantDetails(String id) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorTenantById(id),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          tenant.value = ContractorTenantItem.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('ContractorTenantDetailsController.fetchTenantDetails', e);
    } finally {
      isLoading.value = false;
    }
  }

  void onCallTap() {
    openPhoneDialer(tenant.value.phone);
  }

  void onLandlordCallTap() {
    openPhoneDialer(tenant.value.landlordPhone);
  }

  void onMessageTap() {
    // Open chat
  }
}