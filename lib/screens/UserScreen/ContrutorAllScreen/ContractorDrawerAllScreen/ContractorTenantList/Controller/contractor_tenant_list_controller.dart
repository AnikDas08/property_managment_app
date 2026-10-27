import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';

class ContractorTenantItem {
  final String name;
  final String role;

  ContractorTenantItem({required this.name, required this.role});
}

class ContractorTenantListController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  final List<ContractorTenantItem> tenants = [
    ContractorTenantItem(name: "Sarah Johnson", role: "Tenant"),
    ContractorTenantItem(name: "David Miller", role: "Tenant"),
    ContractorTenantItem(name: "Elena Rostova", role: "Tenant"),
  ];

  void onTenantTap(ContractorTenantItem tenant) {
    Get.toNamed(AppRoutes.contractorTenantDetailsScreen, arguments: tenant);
  }

  void onMessageTap(ContractorTenantItem tenant) {
    // Open chat
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
