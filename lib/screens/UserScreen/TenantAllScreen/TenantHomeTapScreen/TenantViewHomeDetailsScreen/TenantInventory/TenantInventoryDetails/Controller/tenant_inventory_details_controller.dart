import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import '../../TenantInventoryList/Controller/tenant_inventory_list_controller.dart';
import 'package:imusa04_landlord_app/widget/AppImage/app_image.dart';

class InventoryItemDetail {
  final String id;
  final String name;
  final String imagePath;
  final int quantity;
  final String condition;

  InventoryItemDetail({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.quantity,
    required this.condition,
  });

  factory InventoryItemDetail.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? '';
    final name = json['itemName']?.toString() ?? 'Item';

    String imagePath = '';
    final photos = json['itemPhotos'] as List<dynamic>?;
    if (photos != null && photos.isNotEmpty) {
      imagePath = AppApiUrl.resolveImageUrl(photos.first.toString());
    }

    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    final condition = json['condition']?.toString() ?? 'pass';

    return InventoryItemDetail(
      id: id,
      name: name,
      imagePath: imagePath.isNotEmpty ? imagePath : 'assets/images/home_screen_property.png',
      quantity: quantity,
      condition: condition,
    );
  }
}

class TenantInventoryDetailsController extends GetxController {
  final isLoading = false.obs;
  late InventoryCategory category;
  final RxList<InventoryItemDetail> items = <InventoryItemDetail>[].obs;

  @override
  void onInit() {
    super.onInit();
    category = Get.arguments as InventoryCategory? ??
        InventoryCategory(id: '', title: "Room", subtitle: "0 items", icon: Icons.meeting_room_outlined);

    if (category.id.isNotEmpty) {
      fetchRoomItems(category.id);
    }
  }

  Future<void> fetchRoomItems(String roomId) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.inventoryRoomItems(roomId),
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<dynamic>? itemList;
        if (data is Map) {
          itemList = data['items'] as List<dynamic>?;
        } else if (data is List) {
          itemList = data;
        }

        if (itemList != null) {
          items.value = itemList
              .map((e) => InventoryItemDetail.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog("fetchRoomItems", e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void showImagePopup(InventoryItemDetail item) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close_rounded, size: 16.sp, color: const Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(
                  path: item.imagePath,
                  height: 200.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
