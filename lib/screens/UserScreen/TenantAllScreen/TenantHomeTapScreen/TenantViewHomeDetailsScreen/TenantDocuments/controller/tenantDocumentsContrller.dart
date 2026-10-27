import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TenantDocumentItemModel {
  final String id;
  final String title;
  final String dateLabel;
  final String categoryLabel;

  const TenantDocumentItemModel({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.categoryLabel,
  });
}

class TenantDocumentController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxList<TenantDocumentItemModel> allDocuments = <TenantDocumentItemModel>[
    const TenantDocumentItemModel(
      id: 'd1',
      title: 'Lease Agreement Flat 2A.pdf',
      dateLabel: 'Jan 15, 2024',
      categoryLabel: 'Tenancy Agreement',
    ),
    const TenantDocumentItemModel(
      id: 'd2',
      title: 'Gas Certificate 2026',
      dateLabel: 'Mar 2026',
      categoryLabel: 'Gas Certificate',
    ),
    const TenantDocumentItemModel(
      id: 'd3',
      title: 'Gas Certificate 2025',
      dateLabel: 'Mar 2025',
      categoryLabel: 'Gas Certificate',
    ),
    const TenantDocumentItemModel(
      id: 'd4',
      title: 'Gas Certificate 2024',
      dateLabel: 'Mar 2024',
      categoryLabel: 'Gas Certificate',
    ),
    const TenantDocumentItemModel(
      id: 'd5',
      title: 'EICR Report 2025',
      dateLabel: 'Aug 2025',
      categoryLabel: 'Electrical Certificate',
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
  }

  List<TenantDocumentItemModel> get filteredDocuments {
    if (searchQuery.value.isEmpty) {
      return allDocuments;
    }
    return allDocuments.where((doc) {
      final titleMatch = doc.title.toLowerCase().contains(searchQuery.value);
      final categoryMatch = doc.categoryLabel.toLowerCase().contains(searchQuery.value);
      return titleMatch || categoryMatch;
    }).toList();
  }

  void onDocumentTap(TenantDocumentItemModel doc) {
    // Click functionality will be implemented later during API integration
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
