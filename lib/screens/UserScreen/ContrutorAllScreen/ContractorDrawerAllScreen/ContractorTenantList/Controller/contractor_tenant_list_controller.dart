import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../utils/log_print.dart';

class ContractorTenantItem {
  final String id;
  final String tenantId;
  final String name;
  final String role;
  final String email;
  final String phone;
  final String? profileImage;
  final String propertyName;
  final String unitName;
  final String address;
  final String rentAmount;
  final String leaseStartDate;
  final String leaseEndDate;
  final String landlordName;
  final String landlordPhone;
  final String landlordEmail;
  final String status;

  ContractorTenantItem({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    this.profileImage,
    required this.propertyName,
    required this.unitName,
    required this.address,
    required this.rentAmount,
    required this.leaseStartDate,
    required this.leaseEndDate,
    required this.landlordName,
    required this.landlordPhone,
    required this.landlordEmail,
    required this.status,
  });

  factory ContractorTenantItem.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? '';

    // Tenant object
    Map<String, dynamic> tenantMap = {};
    if (json['tenant'] is Map<String, dynamic>) {
      tenantMap = json['tenant'] as Map<String, dynamic>;
    }
    final tenantId = tenantMap['_id']?.toString() ?? '';
    final name = tenantMap['name']?.toString() ?? json['email']?.toString() ?? 'Tenant';
    final roleStr = tenantMap['role']?.toString() ?? 'Tenant';
    final email = tenantMap['email']?.toString() ?? json['email']?.toString() ?? '';
    final pImg = tenantMap['profileImage']?.toString();
    final profileImage = (pImg != null && pImg.isNotEmpty && !pImg.toLowerCase().contains('null'))
        ? AppApiUrl.resolveImageUrl(pImg)
        : null;

    // Landlord object
    Map<String, dynamic> landlordMap = {};
    if (json['landlord'] is Map<String, dynamic>) {
      landlordMap = json['landlord'] as Map<String, dynamic>;
    }
    final landlordName = landlordMap['name']?.toString() ?? '';
    final landlordPhone = landlordMap['phone']?.toString() ?? '';
    final landlordEmail = landlordMap['email']?.toString() ?? '';

    // Phone
    String phone = tenantMap['phone']?.toString() ?? json['phone']?.toString() ?? '';
    if (phone.isEmpty) {
      phone = landlordPhone;
    }

    // Property & Flat
    Map<String, dynamic> propertyMap = {};
    if (json['property'] is Map<String, dynamic>) {
      propertyMap = json['property'] as Map<String, dynamic>;
    }
    final propertyName = propertyMap['propertyName']?.toString() ?? '';
    final street = propertyMap['streetAddress']?.toString() ?? '';
    final postCode = propertyMap['postCode']?.toString() ?? '';
    final address = [street, postCode].where((e) => e.isNotEmpty).join(', ');

    Map<String, dynamic> flatMap = {};
    if (json['flat'] is Map<String, dynamic>) {
      flatMap = json['flat'] as Map<String, dynamic>;
    }
    final unitName = flatMap['unitName']?.toString() ?? '';

    final rentAmount = json['rentAmount']?.toString() ?? flatMap['rentPerMonth']?.toString() ?? '';
    final leaseStartDate = json['leaseStartDate']?.toString() ?? '';
    final leaseEndDate = json['leaseEndDate']?.toString() ?? '';
    final status = json['status']?.toString() ?? tenantMap['status']?.toString() ?? 'active';

    return ContractorTenantItem(
      id: id,
      tenantId: tenantId,
      name: name,
      role: roleStr.isNotEmpty ? '${roleStr[0].toUpperCase()}${roleStr.substring(1)}' : 'Tenant',
      email: email,
      phone: phone,
      profileImage: profileImage,
      propertyName: propertyName,
      unitName: unitName,
      address: address,
      rentAmount: rentAmount,
      leaseStartDate: leaseStartDate,
      leaseEndDate: leaseEndDate,
      landlordName: landlordName,
      landlordPhone: landlordPhone,
      landlordEmail: landlordEmail,
      status: status,
    );
  }
}

class ContractorTenantListController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxList<ContractorTenantItem> allTenants = <ContractorTenantItem>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
    fetchTenants();
  }

  Future<void> fetchTenants() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorTenants,
      );
      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null) {
          allTenants.value = dataList
              .map((e) => ContractorTenantItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog('ContractorTenantListController.fetchTenants', e);
    } finally {
      isLoading.value = false;
    }
  }

  List<ContractorTenantItem> get tenants {
    if (searchQuery.value.isEmpty) {
      return allTenants;
    }
    return allTenants.where((item) {
      final nameMatch = item.name.toLowerCase().contains(searchQuery.value);
      final emailMatch = item.email.toLowerCase().contains(searchQuery.value);
      final propertyMatch = item.propertyName.toLowerCase().contains(searchQuery.value);
      return nameMatch || emailMatch || propertyMatch;
    }).toList();
  }

  void onTenantTap(ContractorTenantItem tenant) {
    Get.toNamed(AppRoutes.contractorTenantDetailsScreen, arguments: tenant.id.isNotEmpty ? tenant.id : tenant);
  }

  Future<void> onMessageTap(ContractorTenantItem tenant) async {
    final participantId =
        tenant.tenantId.isNotEmpty ? tenant.tenantId : tenant.id;
    await ChatNavigator.openChatWithParticipant(
      participantId: participantId,
      participantName: tenant.name,
      avatarUrl: tenant.profileImage,
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}