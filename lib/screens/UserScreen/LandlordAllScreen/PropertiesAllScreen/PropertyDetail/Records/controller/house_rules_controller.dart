// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/house_rules_controller.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:get/get.dart';

import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../controller/property_detail_controller.dart';

class HouseRulesController extends GetxController {
  final RxString houseRulesText = ''.obs;
  final RxList<String> rules = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  late QuillController quillController;

  String? get _propertyId {
    if (!Get.isRegistered<PropertyDetailController>()) return null;
    return Get.find<PropertyDetailController>().property.value?.id;
  }

  @override
  void onInit() {
    super.onInit();
    fetchRules();
  }

  Future<void> fetchRules() async {
    final propertyId = _propertyId;
    if (propertyId == null || propertyId.isEmpty) {
      houseRulesText.value = '';
      rules.clear();
      return;
    }

    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.propertyHouseRules(propertyId),
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final text =
            response['data']['houseRules']?.toString().trim() ?? '';
        houseRulesText.value = text;
        _syncRulesList(text);
      } else {
        houseRulesText.value = '';
        rules.clear();
      }
    } catch (e) {
      errorLog('fetchHouseRules', e);
      houseRulesText.value = '';
      rules.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void _syncRulesList(String text) {
    if (text.isEmpty) {
      rules.clear();
      return;
    }
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    rules.value = lines.isNotEmpty ? lines : [text];
  }

  void openEdit() {
    final doc = Document();
    if (houseRulesText.value.isNotEmpty) {
      doc.insert(0, houseRulesText.value);
    }
    quillController = QuillController(
      document: doc,
      selection: const TextSelection.collapsed(offset: 0),
    );
    Get.toNamed(AppRoutes.editHouseRulesScreen);
  }

  Future<void> saveRules() async {
    final propertyId = _propertyId;
    if (propertyId == null || propertyId.isEmpty) {
      AppSnackBar.error('Property not found');
      return;
    }

    if (isSaving.value) return;
    isSaving.value = true;

    try {
      final text = quillController.document.toPlainText().trim();

      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.propertyHouseRules(propertyId),
        body: {
          'houseRules': text,
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'House rules updated';

        if (response['data'] is Map<String, dynamic> &&
            response['data']['houseRules'] != null) {
          houseRulesText.value =
              response['data']['houseRules'].toString().trim();
        } else {
          houseRulesText.value = text;
        }
        _syncRulesList(houseRulesText.value);

        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('saveHouseRules', e);
      AppSnackBar.error('Failed to update house rules');
    } finally {
      isSaving.value = false;
    }
  }
}
