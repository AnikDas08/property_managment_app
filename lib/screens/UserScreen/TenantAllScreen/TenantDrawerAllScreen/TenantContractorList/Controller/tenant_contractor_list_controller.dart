import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';

class TenantContractorItem {
  final String id;
  final String name;
  final String role;
  final double rating;
  final String profileImage;
  final String phone;
  final String email;
  final String companyName;

  TenantContractorItem({
    required this.id,
    required this.name,
    required this.role,
    required this.rating,
    required this.profileImage,
    required this.phone,
    required this.email,
    required this.companyName,
  });

  factory TenantContractorItem.fromJson(Map<String, dynamic> json) {
    String roleName = '';
    if (json['trades'] != null && json['trades'] is List && json['trades'].isNotEmpty) {
      roleName = json['trades'][0]['name']?.toString() ?? '';
    }

    return TenantContractorItem(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      role: roleName,
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      profileImage: json['contractor'] != null ? json['contractor']['profileImage']?.toString() ?? '' : '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
    );
  }
}

class TenantContractorListController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  List<TenantContractorItem> contractors = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    getContractors();
  }

  Future<void> getContractors() async {
    isLoading = true;
    update();

    try {
      final response = await ApiServices.instance.getServices(AppApiUrl.instance.contractors);
      if (response != null && response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        contractors = data.map((json) => TenantContractorItem.fromJson(json)).toList();
      }
    } catch (e) {
      errorLog('getContractors error', e);
    } finally {
      isLoading = false;
      update();
    }
  }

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
