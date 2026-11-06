import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class InventoryCategory {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  InventoryCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  factory InventoryCategory.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? '';
    final roomName = json['roomName']?.toString() ?? 'Room';
    final roomSize = json['roomSize']?.toString() ?? '0';
    final itemsCount = json['itemsCount'] ?? 0;

    return InventoryCategory(
      id: id,
      title: roomName,
      subtitle: '$roomSize sq ft · $itemsCount item${itemsCount == 1 ? '' : 's'}',
      icon: Icons.meeting_room_outlined,
    );
  }
}

class TenantInventoryListController extends GetxController {
  final isLoading = false.obs;
  final RxString flatId = ''.obs;
  final RxList<InventoryCategory> categories = <InventoryCategory>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      flatId.value = Get.arguments.toString();
    }
    if (flatId.value.isNotEmpty) {
      fetchRooms(flatId.value);
    }
  }

  Future<void> fetchRooms(String id) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatRooms(id),
      );

      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null) {
          categories.value = dataList
              .map((e) => InventoryCategory.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog("fetchRooms", e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void onCategoryTap(InventoryCategory category) {
    Get.toNamed(AppRoutes.tenantInventoryDetailsScreen, arguments: category);
  }
}
