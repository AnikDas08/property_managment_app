import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../TenantInventoryList/Controller/tenant_inventory_list_controller.dart';
import '../../../../../../../../widget/AppImage/app_image.dart';

class InventoryItemDetail {
  final String name;
  final String imagePath;

  InventoryItemDetail({required this.name, required this.imagePath});
}

class TenantInventoryDetailsController extends GetxController {
  late InventoryCategory category;

  final List<InventoryItemDetail> items = [
    InventoryItemDetail(name: "Oven / hob", imagePath: 'assets/images/home_screen_property.png'),
    InventoryItemDetail(name: "Fridge freezer", imagePath: 'assets/images/home_screen_property.png'),
    InventoryItemDetail(name: "Microwave", imagePath: 'assets/images/home_screen_property.png'),
    InventoryItemDetail(name: "Extractor fan", imagePath: 'assets/images/home_screen_property.png'),
    InventoryItemDetail(name: "Worktops", imagePath: 'assets/images/home_screen_property.png'),
  ];

  @override
  void onInit() {
    super.onInit();
    category = Get.arguments as InventoryCategory? ??
        InventoryCategory(title: "Kitchen", subtitle: "95 sq ft · 5 items", icon: Icons.restaurant_outlined);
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
