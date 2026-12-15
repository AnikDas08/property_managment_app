// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/asset_records_controller.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../controller/property_detail_controller.dart';
import '../model/asset_record_model.dart';

class AssetRecordsController extends GetxController {
  AssetRecordsController(this.type);
  final AssetRecordType type;

  final RxList<FlatFilterModel> flatFilters = <FlatFilterModel>[].obs;
  final Rx<FlatFilterModel?> selectedFlatFilter = Rx<FlatFilterModel?>(null);
  final RxList<AssetRecordModel> records = <AssetRecordModel>[].obs;

  // form state (add/edit)
  final nameController = TextEditingController();
  final secondaryController = TextEditingController();
  final modelTypeController = TextEditingController();
  final noteController = TextEditingController();
  final Rx<DateTime?> formExpiryDate = Rx<DateTime?>(null);
  final Rx<String?> formPhotoPath = Rx<String?>(null);
  final Rx<AssetRecordModel?> editingRecord = Rx<AssetRecordModel?>(null);
  final Rx<FlatFilterModel?> formSelectedFlat = Rx<FlatFilterModel?>(null);
  final RxBool isSaving = false.obs;
  final RxBool isLoading = false.obs;

  List<FlatFilterModel> get selectableFlats => flatFilters.toList();

  List<AssetRecordModel> get filteredRecords {
    final f = selectedFlatFilter.value;
    if (f == null) return records;
    return records.where((r) => r.flatGroupId == f.id).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    await fetchFlatFilters();
    await fetchRecords();
  }

  Future<void> fetchFlatFilters() async {
    final List<FlatFilterModel> filters = [];

    if (Get.isRegistered<PropertyDetailController>()) {
      final flats = Get.find<PropertyDetailController>().flats;
      for (final flat in flats) {
        filters.add(
          FlatFilterModel(
            id: flat.id,
            label: flat.displayTitle,
          ),
        );
      }
    }

    flatFilters.value = filters;
    selectedFlatFilter.value = flatFilters.isNotEmpty ? flatFilters.first : null;
  }

  Future<void> fetchRecords() async {
    if (type.isAppliance) {
      await _fetchAppliances();
      return;
    }
    await _fetchSafetyAlarms();
  }

  Future<void> _fetchSafetyAlarms() async {
    final flat = selectedFlatFilter.value;
    if (flat == null || flat.id.isEmpty) {
      records.clear();
      return;
    }

    isLoading.value = true;
    try {
      records.value = await _fetchAlarmsForFlat(flat);
    } catch (e) {
      errorLog('fetchSafetyAlarms', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchAppliances() async {
    final flat = selectedFlatFilter.value;
    if (flat == null || flat.id.isEmpty) {
      records.clear();
      return;
    }

    isLoading.value = true;
    try {
      records.value = await _fetchAppliancesForFlat(flat);
    } catch (e) {
      errorLog('fetchAppliances', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<AssetRecordModel>> _fetchAlarmsForFlat(
    FlatFilterModel flat,
  ) async {
    final response = await ApiServices.instance.getServices(
      AppApiUrl.instance.flatSafetyAlarms(flat.id),
    );

    if (response == null || response['success'] != true) {
      return [];
    }

    final list = response['data'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => _mapSafetyAlarm(item, flat))
        .toList();
  }

  Future<List<AssetRecordModel>> _fetchAppliancesForFlat(
    FlatFilterModel flat,
  ) async {
    final response = await ApiServices.instance.getServices(
      AppApiUrl.instance.flatAppliances(flat.id),
    );

    if (response == null || response['success'] != true) {
      return [];
    }

    final list = response['data'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => _mapAppliance(item, flat))
        .toList();
  }

  AssetRecordModel _mapSafetyAlarm(
    Map<String, dynamic> json,
    FlatFilterModel flat,
  ) {
    final expiryRaw = json['expiry']?.toString();
    final expiry = expiryRaw != null && expiryRaw.isNotEmpty
        ? DateTime.tryParse(expiryRaw)
        : null;

    return AssetRecordModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      flatGroupId: flat.id,
      flatGroupLabel: flat.label,
      name: json['alarmName']?.toString() ?? '',
      secondaryLabel: json['locationInProperty']?.toString() ?? '',
      expiryOrWarrantyLabel:
          expiry != null ? 'Exp: ${_fmtDisplay(expiry)}' : '',
      expiryDate: expiry,
      note: json['note']?.toString() ?? '',
      photoPath: json['alarmPhoto']?.toString(),
    );
  }

  AssetRecordModel _mapAppliance(
    Map<String, dynamic> json,
    FlatFilterModel flat,
  ) {
    final warrantyExpiryRaw = json['warrantyExpiry']?.toString();
    final warrantyExpiry = warrantyExpiryRaw != null && warrantyExpiryRaw.isNotEmpty
        ? DateTime.tryParse(warrantyExpiryRaw)?.toLocal()
        : null;
    final legacyWarranty = json['warranty']?.toString() ?? '';
    final note = json['note']?.toString() ?? '';
    final label = warrantyExpiry != null
        ? 'Exp: ${_fmtDisplay(warrantyExpiry)}'
        : legacyWarranty;

    return AssetRecordModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      flatGroupId: flat.id,
      flatGroupLabel: flat.label,
      name: json['applianceName']?.toString() ?? '',
      secondaryLabel: json['brand']?.toString() ?? '',
      expiryOrWarrantyLabel: label,
      expiryDate: warrantyExpiry,
      modelType: json['modelNote']?.toString() ?? '',
      warranty: legacyWarranty,
      note: note,
      photoPath: json['appliancePhoto']?.toString(),
    );
  }

  void selectFlatFilter(FlatFilterModel? f) {
    selectedFlatFilter.value = f;
    fetchRecords();
  }

  void startAdd() {
    editingRecord.value = null;
    nameController.clear();
    secondaryController.clear();
    modelTypeController.clear();
    noteController.clear();
    formExpiryDate.value = null;
    formPhotoPath.value = null;
    formSelectedFlat.value = selectedFlatFilter.value;
  }

  void startEdit(AssetRecordModel r) {
    editingRecord.value = r;
    nameController.text = r.name;
    secondaryController.text = r.secondaryLabel;
    modelTypeController.text = r.modelType;
    noteController.text = r.note;
    formExpiryDate.value = r.expiryDate;
    formPhotoPath.value = r.photoPath;
    formSelectedFlat.value = selectableFlats.firstWhereOrNull(
      (f) => f.id == r.flatGroupId,
    );
  }

  Future<void> pickFormPhoto() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) formPhotoPath.value = file.path;
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (file != null) formPhotoPath.value = file.path;
      },
    );
  }

  /// Returns success message on success (caller closes dialog then shows snackbar),
  /// or null on failure (error snackbar already shown).
  Future<String?> saveForm() async {
    if (type.isAppliance) {
      return _saveApplianceApi();
    }
    return _saveSafetyAlarmApi();
  }

  Future<String?> _saveApplianceApi() async {
    final isEdit = editingRecord.value != null;
    final flat = formSelectedFlat.value ??
        (isEdit
            ? selectableFlats.firstWhereOrNull(
                (f) => f.id == editingRecord.value!.flatGroupId,
              )
            : null);

    if (flat == null || flat.id.isEmpty) {
      AppSnackBar.error('Please select a flat');
      return null;
    }
    if (nameController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter appliance name');
      return null;
    }

    if (isSaving.value) return null;
    isSaving.value = true;

    try {
      final Map<String, dynamic> applianceData = {
        'applianceName': nameController.text.trim(),
        'brand': secondaryController.text.trim(),
        'modelNote': modelTypeController.text.trim(),
        if (formExpiryDate.value != null)
          'warrantyExpiry': _fmtApi(formExpiryDate.value!),
        if (noteController.text.trim().isNotEmpty)
          'note': noteController.text.trim(),
      };

      final List<Map<String, String>> files = [];
      final photo = formPhotoPath.value;
      if (photo != null &&
          photo.isNotEmpty &&
          !photo.startsWith('http://') &&
          !photo.startsWith('https://') &&
          !photo.startsWith('/uploads') &&
          !photo.startsWith('assets/')) {
        files.add({
          'name': 'appliancePhoto',
          'image': photo,
        });
      }

      // Create: POST /flats/:id/appliances
      // Edit:   PATCH /flats/:id/appliances/:applianceId
      final String url = isEdit
          ? AppApiUrl.instance.flatAppliance(flat.id, editingRecord.value!.id)
          : AppApiUrl.instance.flatAppliances(flat.id);

      final response = await ApiServices.instance.multipartImage(
        url,
        method: isEdit ? 'PATCH' : 'POST',
        body: {
          'data': jsonEncode(applianceData),
        },
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit
                ? 'Appliance updated successfully'
                : 'Appliance saved successfully');

        selectedFlatFilter.value = flatFilters.firstWhereOrNull(
              (f) => f.id == flat.id,
            ) ??
            flat;
        await fetchRecords();
        return message;
      }

      if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
      return null;
    } catch (e) {
      errorLog('saveAppliance', e);
      AppSnackBar.error(
        isEdit ? 'Failed to update appliance' : 'Failed to save appliance',
      );
      return null;
    } finally {
      isSaving.value = false;
    }
  }

  Future<String?> _saveSafetyAlarmApi() async {
    final isEdit = editingRecord.value != null;
    final flat = formSelectedFlat.value ??
        (isEdit
            ? selectableFlats.firstWhereOrNull(
                (f) => f.id == editingRecord.value!.flatGroupId,
              )
            : null);

    if (flat == null || flat.id.isEmpty) {
      AppSnackBar.error('Please select a flat');
      return null;
    }
    if (nameController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter alarm name');
      return null;
    }
    if (secondaryController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter location in property');
      return null;
    }
    if (formExpiryDate.value == null) {
      AppSnackBar.error('Please select expiry date');
      return null;
    }

    if (isSaving.value) return null;
    isSaving.value = true;

    try {
      final Map<String, dynamic> alarmData = {
        'alarmName': nameController.text.trim(),
        'locationInProperty': secondaryController.text.trim(),
        'expiry': _fmtApi(formExpiryDate.value!),
        if (noteController.text.trim().isNotEmpty)
          'note': noteController.text.trim(),
      };

      final List<Map<String, String>> files = [];
      final photo = formPhotoPath.value;
      if (photo != null &&
          photo.isNotEmpty &&
          !photo.startsWith('http://') &&
          !photo.startsWith('https://') &&
          !photo.startsWith('/uploads') &&
          !photo.startsWith('assets/')) {
        files.add({
          'name': 'alarmPhoto',
          'image': photo,
        });
      }

      // Create: POST /flats/:id/safety-alarms
      // Edit:   PATCH /flats/:id/safety-alarms/:alarmId
      final String url = isEdit
          ? AppApiUrl.instance.flatSafetyAlarm(flat.id, editingRecord.value!.id)
          : AppApiUrl.instance.flatSafetyAlarms(flat.id);

      final response = await ApiServices.instance.multipartImage(
        url,
        method: isEdit ? 'PATCH' : 'POST',
        body: {
          'data': jsonEncode(alarmData),
        },
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit
                ? 'Alarm updated successfully'
                : 'Alarm saved successfully');

        selectedFlatFilter.value = flatFilters.firstWhereOrNull(
              (f) => f.id == flat.id,
            ) ??
            flat;
        await fetchRecords();
        return message;
      }

      if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
      return null;
    } catch (e) {
      errorLog('saveSafetyAlarm', e);
      AppSnackBar.error(
        isEdit ? 'Failed to update alarm' : 'Failed to save alarm',
      );
      return null;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteRecord(String id) async {
    final record = records.firstWhereOrNull((r) => r.id == id);
    final flatId = record?.flatGroupId ?? selectedFlatFilter.value?.id;
    if (flatId == null || flatId.isEmpty) {
      AppSnackBar.error('Flat not found');
      return;
    }

    final url = type.isAppliance
        ? AppApiUrl.instance.flatAppliance(flatId, id)
        : AppApiUrl.instance.flatSafetyAlarm(flatId, id);
    final label = type.isAppliance ? 'Appliance' : 'Alarm';

    try {
      final response = await ApiServices.instance.deleteServices(url: url);

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        final message =
            response['message']?.toString() ?? '$label deleted successfully';
        await fetchRecords();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteRecord', e);
      AppSnackBar.error('Failed to delete ${label.toLowerCase()}');
    }
  }

  String _fmtDisplay(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _fmtApi(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  void onClose() {
    nameController.dispose();
    secondaryController.dispose();
    modelTypeController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
