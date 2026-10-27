import 'package:get/get.dart';
import '../../TenantContractorList/Controller/tenant_contractor_list_controller.dart';

class TenantContractorDetailsController extends GetxController {
  late TenantContractorItem contractor;

  @override
  void onInit() {
    super.onInit();
    contractor = Get.arguments as TenantContractorItem? ??
        TenantContractorItem(name: "Annette Black", role: "Electrician", rating: "4.8");
  }

  void onCallTap() {
    // initiate call
  }

  void onMessageTap() {
    // open chat
  }
}
