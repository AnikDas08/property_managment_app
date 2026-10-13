import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';

class TenantContractorItem {
  final String name;
  final String role;
  final String rating;

  TenantContractorItem({required this.name, required this.role, required this.rating});
}

class TenantContractorListController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  final List<TenantContractorItem> contractors = [
    TenantContractorItem(name: "Wade Warr", role: "Electrician", rating: "4.8"),
    TenantContractorItem(name: "Annette Black", role: "Heating engineer", rating: "4.7"),
    TenantContractorItem(name: "Guy Hawkins", role: "Plumber", rating: "4.8"),
  ];

  void onContractorTap(TenantContractorItem contractor) {
    Get.toNamed(AppRoutes.tenantContractorDetailsScreen, arguments: contractor);
  }

  void onMessageTap(TenantContractorItem contractor) {
    // Open chat
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
