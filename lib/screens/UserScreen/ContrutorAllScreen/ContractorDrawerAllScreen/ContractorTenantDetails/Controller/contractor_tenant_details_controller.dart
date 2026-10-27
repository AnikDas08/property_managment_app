import 'package:get/get.dart';
import '../../ContractorTenantList/Controller/contractor_tenant_list_controller.dart';

class ContractorTenantDetailsController extends GetxController {
  late ContractorTenantItem tenant;

  @override
  void onInit() {
    super.onInit();
    tenant = Get.arguments as ContractorTenantItem? ??
        ContractorTenantItem(name: "Sarah Johnson", role: "Tenant");
  }

  void onCallTap() {
    // initiate call
  }

  void onMessageTap() {
    // open chat
  }
}
