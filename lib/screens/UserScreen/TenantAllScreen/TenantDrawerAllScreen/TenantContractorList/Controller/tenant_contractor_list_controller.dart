import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../utils/log_print.dart';

class TenantContractorItem {
  final String id;
  /// User account id for chat (`participant`). Falls back to [id] when absent.
  final String userId;
  final String name;
  final String role;
  final double rating;
  final String profileImage;
  final String phone;
  final String email;
  final String companyName;

  TenantContractorItem({
    required this.id,
    this.userId = '',
    required this.name,
    required this.role,
    required this.rating,
    required this.profileImage,
    required this.phone,
    required this.email,
    required this.companyName,
  });

  String get chatParticipantId => userId.isNotEmpty ? userId : id;

  factory TenantContractorItem.fromJson(Map<String, dynamic> json) {
    String roleName = '';
    if (json['trades'] != null && json['trades'] is List && json['trades'].isNotEmpty) {
      roleName = json['trades'][0]['name']?.toString() ?? '';
    }

    final contractor = json['contractor'] is Map
        ? Map<String, dynamic>.from(json['contractor'] as Map)
        : null;
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : (contractor?['user'] is Map
            ? Map<String, dynamic>.from(contractor!['user'] as Map)
            : null);

    final id = json['_id']?.toString() ??
        json['id']?.toString() ??
        contractor?['_id']?.toString() ??
        contractor?['id']?.toString() ??
        '';

    final userId = contractor?['_id']?.toString() ??
        contractor?['id']?.toString() ??
        user?['_id']?.toString() ??
        user?['id']?.toString() ??
        json['userId']?.toString() ??
        '';

    final profileImage = json['profileImage']?.toString() ??
        contractor?['profileImage']?.toString() ??
        user?['profileImage']?.toString() ??
        '';

    return TenantContractorItem(
      id: id,
      userId: userId,
      name: json['name']?.toString() ??
          contractor?['name']?.toString() ??
          user?['name']?.toString() ??
          '',
      role: roleName,
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      profileImage: profileImage,
      phone: json['phone']?.toString() ??
          contractor?['phone']?.toString() ??
          user?['phone']?.toString() ??
          '',
      email: json['email']?.toString() ??
          contractor?['email']?.toString() ??
          user?['email']?.toString() ??
          '',
      companyName: json['companyName']?.toString() ??
          contractor?['companyName']?.toString() ??
          '',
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

  Future<void> onMessageTap(TenantContractorItem contractor) async {
    await ChatNavigator.openChatWithParticipant(
      participantId: contractor.chatParticipantId,
      participantName: contractor.name,
      avatarUrl: contractor.profileImage.isNotEmpty
          ? contractor.profileImage
          : null,
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
