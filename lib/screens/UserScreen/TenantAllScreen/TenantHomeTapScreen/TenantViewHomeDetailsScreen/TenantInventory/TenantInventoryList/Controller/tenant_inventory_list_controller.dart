import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../../../routes/app_routes/app_routes.dart';

class InventoryCategory {
  final String title;
  final String subtitle;
  final IconData icon;

  InventoryCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class TenantInventoryListController extends GetxController {
  final List<InventoryCategory> categories = [
    InventoryCategory(title: "Kitchen", subtitle: "95 sq ft · 5 items", icon: Icons.restaurant_outlined),
    InventoryCategory(title: "Living room", subtitle: "180 sq ft · 5 items", icon: Icons.chair_outlined),
    InventoryCategory(title: "Bedroom", subtitle: "135 sq ft · 5 items", icon: Icons.bed_outlined),
    InventoryCategory(title: "Bathroom", subtitle: "50 sq ft · 5 items", icon: Icons.bathtub_outlined),
    InventoryCategory(title: "Hallway", subtitle: "45 sq ft · 5 items", icon: Icons.door_front_door_outlined),
  ];

  void onCategoryTap(InventoryCategory category) {
    Get.toNamed(AppRoutes.tenantInventoryDetailsScreen, arguments: category);
  }
}
