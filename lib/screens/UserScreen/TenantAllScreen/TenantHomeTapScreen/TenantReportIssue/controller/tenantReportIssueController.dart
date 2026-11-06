import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceTapScreen/controller/mantenanceTapController.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class IssueTypeOptionModel {
  final String id;
  final String name;

  const IssueTypeOptionModel({required this.id, required this.name});

  factory IssueTypeOptionModel.fromJson(Map<String, dynamic> json) {
    return IssueTypeOptionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['label']?.toString() ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueTypeOptionModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class TenantReportIssueController extends GetxController {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final RxInt selectedPriorityIndex = 1.obs; // 0: Low, 1: Medium, 2: High
  final RxList<String> mediaPaths = <String>[].obs;
  final ImagePicker _picker = ImagePicker();

  final isSubmitting = false.obs;
  final isLoadingData = false.obs;

  final RxString propertyId = ''.obs;
  final RxString flatId = ''.obs;

  final RxList<IssueTypeOptionModel> issueTypeOptionsList = <IssueTypeOptionModel>[].obs;
  final Rx<IssueTypeOptionModel?> selectedIssueTypeOption = Rx<IssueTypeOptionModel?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    isLoadingData.value = true;
    try {
      // 1. Fetch active tenancy to get propertyId and flatId
      final tenancyResp = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantMyTenancy,
      );

      if (tenancyResp != null && tenancyResp['success'] == true) {
        final data = tenancyResp['data'] as Map<String, dynamic>?;
        if (data != null) {
          final prop = data['property'] as Map<String, dynamic>?;
          if (prop != null) {
            propertyId.value = prop['_id']?.toString() ?? prop['id']?.toString() ?? '';
          }
          final fl = data['flat'] as Map<String, dynamic>?;
          if (fl != null) {
            flatId.value = fl['_id']?.toString() ?? fl['id']?.toString() ?? '';
          }
        }
      }

      // 2. Fetch issue types options
      final optionsResp = await ApiServices.instance.getServices(
        AppApiUrl.instance.appOptions,
        queryParameters: {'type': 'issue_type'},
      );

      if (optionsResp != null && optionsResp['success'] == true) {
        final list = optionsResp['data'] as List<dynamic>? ?? [];
        final parsedList = list
            .whereType<Map<String, dynamic>>()
            .where((e) => e['isActive'] != false)
            .map(IssueTypeOptionModel.fromJson)
            .where((t) => t.id.isNotEmpty && t.name.isNotEmpty)
            .toList();

        if (parsedList.isNotEmpty) {
          issueTypeOptionsList.value = parsedList;
          selectedIssueTypeOption.value = parsedList.first;
        }
      }
    } catch (e) {
      errorLog("fetchInitialData", e);
    } finally {
      isLoadingData.value = false;
    }
  }

  void onPriorityChanged(int index) {
    selectedPriorityIndex.value = index;
  }

  Future<void> onAddMediaTap() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        try {
          final XFile? file = await _picker.pickImage(
            source: ImageSource.camera,
            imageQuality: 80,
          );
          if (file != null && file.path.isNotEmpty) {
            mediaPaths.add(file.path);
          }
        } catch (e) {
          AppSnackBar.error('Failed to open camera');
        }
      },
      onGallery: () async {
        try {
          final List<XFile> files = await _picker.pickMultipleMedia(
            imageQuality: 80,
          );
          if (files.isNotEmpty) {
            for (final file in files) {
              if (file.path.isNotEmpty) {
                mediaPaths.add(file.path);
              }
            }
          } else {
            final XFile? file = await _picker.pickMedia(
              imageQuality: 80,
            );
            if (file != null && file.path.isNotEmpty) {
              mediaPaths.add(file.path);
            }
          }
        } catch (e) {
          try {
            final XFile? file = await _picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (file != null && file.path.isNotEmpty) {
              mediaPaths.add(file.path);
            }
          } catch (_) {
            AppSnackBar.error('Failed to open gallery');
          }
        }
      },
    );
  }

  void onRemoveMedia(int index) {
    if (index >= 0 && index < mediaPaths.length) {
      mediaPaths.removeAt(index);
    }
  }

  Future<void> onSubmitIssue() async {
    if (titleController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter issue title');
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter issue description');
      return;
    }

    isSubmitting.value = true;
    try {
      final priorityStr = switch (selectedPriorityIndex.value) {
        0 => 'low',
        1 => 'medium',
        2 => 'high',
        _ => 'medium',
      };

      final Map<String, dynamic> dataMap = {
        'issueTitle': titleController.text.trim(),
        if (selectedIssueTypeOption.value != null)
          'issueType': selectedIssueTypeOption.value!.id,
        'priority': priorityStr,
        'description': descriptionController.text.trim(),
        'locationType': flatId.value.isNotEmpty ? 'unit' : 'communal',
        if (propertyId.value.isNotEmpty) 'property': propertyId.value,
        if (flatId.value.isNotEmpty) 'flat': flatId.value,
        'paidBy': 'landlord',
      };

      final Map<String, dynamic> body = {
        'data': jsonEncode(dataMap),
        ...dataMap,
      };

      final List<Map<String, String>> files = [];
      for (final path in mediaPaths) {
        if (path.isNotEmpty && !path.startsWith('assets/')) {
          files.add({
            'name': 'attachment',
            'path': path,
          });
        }
      }

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.maintenance,
        body: body,
        files: files,
      );

      if (response != null && (response['success'] == true || response['_id'] != null || response['data'] != null)) {
        if (Get.isRegistered<MantenanceTapController>()) {
          Get.find<MantenanceTapController>().fetchMaintenanceIssues();
        }

        Get.back();
        AppSnackBar.success('Maintenance issue logged successfully');
      }
    } catch (e) {
      errorLog("onSubmitIssue", e);
      AppSnackBar.error('Failed to submit maintenance issue');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
