// lib/screens/UserScreen/LandlordAllScreen/Properties/controller/properties_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../model/properties_filter.dart';

class PropertiesController extends GetxController {
  // ── List ──
  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final Rx<PropertiesFilter> selectedFilter = PropertiesFilter.all.obs;
  final isLoading = false.obs;

  // ── Stats ──
  final Rx<int?> statsTotalProperties = Rx<int?>(null);
  final Rx<int?> statsTotalUnits = Rx<int?>(null);
  final Rx<String?> statsOverallOccupancy = Rx<String?>(null);

  // ── Property Types (ordered: Semi Detached / Detached / Terrace / Flat / Bungalows) ──
  static const List<String> clientPropertyTypeOrder = [
    'Semi Detached',
    'Detached',
    'Terrace',
    'Flat',
    'Bungalows',
  ];

  final RxList<PropertyTypeModel> propertyTypes = <PropertyTypeModel>[
    const PropertyTypeModel(id: 'Semi Detached', name: 'Semi Detached', type: 'property_type'),
    const PropertyTypeModel(id: 'Detached', name: 'Detached', type: 'property_type'),
    const PropertyTypeModel(id: 'Terrace', name: 'Terrace', type: 'property_type'),
    const PropertyTypeModel(id: 'Flat', name: 'Flat', type: 'property_type'),
    const PropertyTypeModel(id: 'Bungalows', name: 'Bungalows', type: 'property_type'),
  ].obs;
  final isLoadingPropertyTypes = false.obs;

  PropertyTypeModel? get selectedFormPropertyType {
    if (formPropertyType.value == null) return null;
    return propertyTypes.firstWhereOrNull(
      (t) =>
          (formPropertyType.value!.id.isNotEmpty && t.id == formPropertyType.value!.id) ||
          (t.name.isNotEmpty &&
              t.name.trim().toLowerCase() == formPropertyType.value!.name.trim().toLowerCase()),
    );
  }

  // ── Form (shared by Add & Edit) ──
  final Rx<PropertyModel?> editingProperty = Rx<PropertyModel?>(null);
  bool get isEditing => editingProperty.value != null;
  /// When true, edit form shows only Info-tab Property Information fields.
  final RxBool editInfoOnly = false.obs;

  final RxList<String> formPhotoPaths = <String>[].obs;
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final postcodeController = TextEditingController();
  final floorsController = TextEditingController();
  final Rx<PropertyType?> formPropertyType = Rx<PropertyType?>(null);
  final isHmo = false.obs;
  final yearBuiltController = TextEditingController();
  final Rx<DateTime?> formDatePurchased = Rx<DateTime?>(null);
  final datePurchasedController = TextEditingController();
  final valuationController = TextEditingController();
  final Rx<DateTime?> formValuationDate = Rx<DateTime?>(null);
  final valuationDateController = TextEditingController();
  final totalSizeController = TextEditingController();
  final alarmCodeController = TextEditingController();
  final Rx<EpcRating?> formEpcRating = Rx<EpcRating?>(null);
  final Rx<DateTime?> formEpcExpiry = Rx<DateTime?>(null);
  final epcExpiryController = TextEditingController();
  final Rx<DateTime?> formInsuranceRenewal = Rx<DateTime?>(null);
  final insuranceRenewalController = TextEditingController();
  final Rx<DateTime?> formMortgageRenewal = Rx<DateTime?>(null);
  final Rx<CouncilTaxBand?> formCouncilTaxBand = Rx<CouncilTaxBand?>(null);
  final notesController = TextEditingController();
  final canSubmitRx = false.obs;
  final isSubmitting = false.obs;

  int get totalPropertiesCount => statsTotalProperties.value ?? properties.length;
  int get totalUnitsCount => statsTotalUnits.value ?? properties.fold(0, (sum, p) => sum + p.totalUnitsCount);
  int get totalOccupiedUnitsCount => properties.fold(0, (sum, p) => sum + p.occupiedUnitsCount);
  int get overallOccupancyPercentage => totalUnitsCount == 0 ? 0 : ((totalOccupiedUnitsCount / totalUnitsCount) * 100).round();
  String get overallOccupancyText => statsOverallOccupancy.value ?? '$overallOccupancyPercentage%';

  int get occupiedPropertiesCount => properties.where((p) => !p.isFullyVacant).length;
  int get vacantPropertiesCount => properties.where((p) => p.isFullyVacant).length;

  List<PropertyModel> get filteredProperties {
    switch (selectedFilter.value) {
      case PropertiesFilter.occupied:
        return properties.where((p) => !p.isFullyVacant).toList();
      case PropertiesFilter.vacant:
        return properties.where((p) => p.isFullyVacant).toList();
      case PropertiesFilter.all:
        return properties;
    }
  }

  static String formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  void onInit() {
    super.onInit();
    fetchProperties();
    fetchPropertyTypes();
    nameController.addListener(_validate);
    addressController.addListener(_validate);
  }

  void _validate() {
    if (editInfoOnly.value) {
      canSubmitRx.value = addressController.text.trim().isNotEmpty;
      return;
    }
    canSubmitRx.value = nameController.text.trim().isNotEmpty &&
        addressController.text.trim().isNotEmpty;
  }

  void selectFilter(PropertiesFilter filter) => selectedFilter.value = filter;

  Future<void> fetchPropertyTypes() async {
    isLoadingPropertyTypes.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.appOptions,
        queryParameters: {'type': 'property_type'},
      );

      final List<PropertyTypeModel> backendTypes = [];
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        backendTypes.addAll(list
            .whereType<Map<String, dynamic>>()
            .map((item) => PropertyTypeModel.fromJson(item)));
      }

      // Preserve exact client order:
      // Semi Detached / Detached / Terrace / Flat / Bungalows
      final List<PropertyTypeModel> ordered = [];
      for (final name in clientPropertyTypeOrder) {
        final match = backendTypes.firstWhereOrNull(
          (b) => b.name.trim().toLowerCase() == name.toLowerCase(),
        );
        if (match != null) {
          ordered.add(match);
        } else {
          ordered.add(PropertyTypeModel(id: name, name: name, type: 'property_type'));
        }
      }

      // Any additional property types from backend not in predefined list
      for (final b in backendTypes) {
        if (!ordered.any((o) => o.id == b.id || o.name.toLowerCase() == b.name.toLowerCase())) {
          ordered.add(b);
        }
      }

      propertyTypes.value = ordered;
    } catch (e) {
      errorLog("fetchPropertyTypes", e);
    } finally {
      isLoadingPropertyTypes.value = false;
    }
  }

  Future<void> fetchProperties() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.properties,
      );

      if (response != null && response['success'] == true) {
        if (response['stats'] is Map<String, dynamic>) {
          final stats = response['stats'] as Map<String, dynamic>;
          statsTotalProperties.value = (stats['totalProperties'] as num?)?.toInt();
          statsTotalUnits.value = (stats['totalUnits'] as num?)?.toInt();
          statsOverallOccupancy.value = stats['overallOccupancy']?.toString();
        }
        final list = response['data'] as List<dynamic>? ?? [];
        properties.value = list
            .whereType<Map<String, dynamic>>()
            .map((item) => PropertyModel.fromJson(item))
            .toList();
      }
    } catch (e) {
      errorLog("fetchProperties", e);
    } finally {
      isLoading.value = false;
    }
  }

  void openAddProperty() {
    editingProperty.value = null;
    editInfoOnly.value = false;
    _resetForm();
    if (propertyTypes.isEmpty) fetchPropertyTypes();
    Get.toNamed(AppRoutes.propertyFormScreen);
  }

  Future<void> openEditProperty(
    PropertyModel property, {
    bool infoOnly = false,
  }) async {
    editingProperty.value = property;
    editInfoOnly.value = infoOnly;
    // Photos are managed separately (Info → View all), not on edit form.
    formPhotoPaths.clear();
    nameController.text = property.name;
    addressController.text = property.streetAddress ?? property.address ?? '';
    postcodeController.text = property.postcode ?? '';
    floorsController.text = property.floorsInBuilding ?? '';
    final propType = property.propertyType;
    formPropertyType.value = propertyTypes.firstWhereOrNull(
      (t) =>
          (propType?.id.isNotEmpty == true && t.id == propType!.id) ||
          (propType?.name.isNotEmpty == true &&
              t.name.trim().toLowerCase() == propType!.name.trim().toLowerCase()),
    ) ?? propType;
    isHmo.value = property.isHmo;
    yearBuiltController.text = property.yearBuilt ?? '';
    formDatePurchased.value = property.datePurchased;
    datePurchasedController.text = property.datePurchased != null ? _formatDateForApi(property.datePurchased!) : '';
    valuationController.text = property.valuation != null ? property.valuation!.toStringAsFixed(0) : '';
    formValuationDate.value = property.valuationDate;
    valuationDateController.text = property.valuationDate != null ? _formatDateForApi(property.valuationDate!) : '';
    totalSizeController.text = property.totalSizeSqft ?? '';
    alarmCodeController.text = property.alarmCode ?? '';
    formEpcRating.value = property.epcRating;
    formEpcExpiry.value = property.epcExpiry;
    epcExpiryController.text = property.epcExpiry != null ? _formatDateForApi(property.epcExpiry!) : '';
    formInsuranceRenewal.value = property.insuranceRenewal;
    insuranceRenewalController.text = property.insuranceRenewal != null ? _formatDateForApi(property.insuranceRenewal!) : '';
    formMortgageRenewal.value = property.mortgageRenewal;
    formCouncilTaxBand.value = property.councilTaxBand;
    notesController.text = property.notes ?? '';
    _validate();
    if (propertyTypes.isEmpty) await fetchPropertyTypes();
    await Get.toNamed(AppRoutes.propertyFormScreen);
  }

  void _resetForm() {
    editInfoOnly.value = false;
    formPhotoPaths.clear();
    nameController.clear();
    addressController.clear();
    postcodeController.clear();
    floorsController.clear();
    formPropertyType.value = null;
    isHmo.value = false;
    yearBuiltController.clear();
    formDatePurchased.value = null;
    datePurchasedController.clear();
    valuationController.clear();
    formValuationDate.value = null;
    valuationDateController.clear();
    totalSizeController.clear();
    alarmCodeController.clear();
    formEpcRating.value = null;
    formEpcExpiry.value = null;
    epcExpiryController.clear();
    formInsuranceRenewal.value = null;
    insuranceRenewalController.clear();
    formMortgageRenewal.value = null;
    formCouncilTaxBand.value = null;
    notesController.clear();
  }

  Future<void> pickPropertyPhoto() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        // NOTE: uses image_picker directly, same as Announcement/Maintenance flows.
      },
      onGallery: () async {},
    );
  }

  void addPickedPhoto(String path) => formPhotoPaths.add(path);
  void addPickedPhotos(List<String> paths) => formPhotoPaths.addAll(paths);
  void setPickedPhoto(String path) => formPhotoPaths.value = [path];
  void clearPhoto() => formPhotoPaths.clear();
  void removePhoto(int index) {
    if (index >= 0 && index < formPhotoPaths.length) {
      formPhotoPaths.removeAt(index);
    }
  }

  DateTime? tryParseDate(String text) {
    final clean = text.trim();
    if (clean.length == 10) {
      try {
        final parts = clean.split('-');
        if (parts.length == 3) {
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final day = int.parse(parts[2]);
          if (year >= 1900 && year <= 2100 && month >= 1 && month <= 12 && day >= 1 && day <= 31) {
            return DateTime(year, month, day);
          }
        }
      } catch (_) {}
    }
    return null;
  }

  void onDatePurchasedChanged(String v) {
    formDatePurchased.value = tryParseDate(v);
  }

  void onValuationDateChanged(String v) {
    formValuationDate.value = tryParseDate(v);
  }

  void onEpcExpiryChanged(String v) {
    formEpcExpiry.value = tryParseDate(v);
  }

  void onInsuranceRenewalChanged(String v) {
    formInsuranceRenewal.value = tryParseDate(v);
  }

  Future<void> pickFormDate(BuildContext context, Rx<DateTime?> target) async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime(2100));
    if (picked != null) target.value = picked;
  }

  String _formatDateForApi(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> submitProperty() async {
    if (!canSubmitRx.value || isSubmitting.value) return;
    isSubmitting.value = true;

    try {
      final Map<String, dynamic> propertyData = {};

      if (isEditing && editingProperty.value != null) {
        final orig = editingProperty.value!;

        // 1. propertyName (full edit only)
        if (!editInfoOnly.value) {
          final currName = nameController.text.trim();
          if (currName != orig.name.trim()) {
            propertyData["propertyName"] = currName;
          }
        }

        // 2. streetAddress
        final currStreet = addressController.text.trim();
        final origStreet = (orig.streetAddress ?? orig.address ?? '').trim();
        if (currStreet != origStreet) {
          propertyData["streetAddress"] = currStreet;
        }

        // 3. postCode
        final currPost = postcodeController.text.trim();
        final origPost = (orig.postcode ?? '').trim();
        if (currPost != origPost) {
          propertyData["postCode"] = currPost;
        }

        // 4. floorsInBuilding (full edit only)
        if (!editInfoOnly.value) {
          final currFloors = floorsController.text.trim();
          final origFloors = (orig.floorsInBuilding ?? '').trim();
          if (currFloors != origFloors) {
            propertyData["floorsInBuilding"] = currFloors;
          }
        }

        // 5. propertyType
        final currTypeId = formPropertyType.value?.id;
        final origTypeId = orig.propertyType?.id;
        if (currTypeId != null && currTypeId.isNotEmpty && currTypeId != origTypeId) {
          propertyData["propertyType"] = currTypeId;
        }

        // 6. isHmo (full edit only)
        if (!editInfoOnly.value && isHmo.value != orig.isHmo) {
          propertyData["isHmo"] = isHmo.value;
        }

        // 7. yearBuilt
        final currYear = yearBuiltController.text.trim();
        final origYear = (orig.yearBuilt ?? '').trim();
        if (currYear != origYear) {
          propertyData["yearBuilt"] = currYear;
        }

        // 8. datePurchased
        final currPurchased = formDatePurchased.value != null
            ? _formatDateForApi(formDatePurchased.value!)
            : (tryParseDate(datePurchasedController.text) != null
                ? datePurchasedController.text.trim()
                : null);
        final origPurchased = orig.datePurchased != null
            ? _formatDateForApi(orig.datePurchased!)
            : null;
        if (currPurchased != null && currPurchased != origPurchased) {
          propertyData["datePurchased"] = currPurchased;
        }

        // 9. valuation
        final currValuation = valuationController.text.trim().isNotEmpty
            ? num.tryParse(valuationController.text.trim())
            : null;
        if (currValuation != null && currValuation != orig.valuation) {
          propertyData["valuation"] = currValuation;
        }

        // 10. valuationDate
        final currValDate = formValuationDate.value != null
            ? _formatDateForApi(formValuationDate.value!)
            : (tryParseDate(valuationDateController.text) != null
                ? valuationDateController.text.trim()
                : null);
        final origValDate = orig.valuationDate != null
            ? _formatDateForApi(orig.valuationDate!)
            : null;
        if (currValDate != null && currValDate != origValDate) {
          propertyData["valuationDate"] = currValDate;
        }

        // 11. epcRating
        final currEpc = formEpcRating.value?.value;
        final origEpc = orig.epcRating?.value;
        if (currEpc != null && currEpc != origEpc) {
          propertyData["epcRating"] = currEpc;
        }

        // 12. epcExpireDate
        final currEpcExp = formEpcExpiry.value != null
            ? _formatDateForApi(formEpcExpiry.value!)
            : (tryParseDate(epcExpiryController.text) != null
                ? epcExpiryController.text.trim()
                : null);
        final origEpcExp = orig.epcExpiry != null
            ? _formatDateForApi(orig.epcExpiry!)
            : null;
        if (currEpcExp != null && currEpcExp != origEpcExp) {
          propertyData["epcExpireDate"] = currEpcExp;
        }

        // 13. insuranceRenewal
        final currIns = formInsuranceRenewal.value != null
            ? _formatDateForApi(formInsuranceRenewal.value!)
            : (tryParseDate(insuranceRenewalController.text) != null
                ? insuranceRenewalController.text.trim()
                : null);
        final origIns = orig.insuranceRenewal != null
            ? _formatDateForApi(orig.insuranceRenewal!)
            : null;
        if (currIns != null && currIns != origIns) {
          propertyData["insuranceRenewal"] = currIns;
        }

        // 14. councilTax
        final currCouncil = formCouncilTaxBand.value?.value;
        final origCouncil = orig.councilTaxBand?.value;
        if (currCouncil != null && currCouncil != origCouncil) {
          propertyData["councilTax"] = currCouncil;
        }

        // 15. buildingNotes
        final currNotes = notesController.text.trim();
        final origNotes = (orig.notes ?? '').trim();
        if (currNotes != origNotes) {
          propertyData["buildingNotes"] = currNotes;
        }
      } else {
        // CREATE: Send full payload
        propertyData.addAll({
          "propertyName": nameController.text.trim(),
          "streetAddress": addressController.text.trim(),
          if (postcodeController.text.trim().isNotEmpty)
            "postCode": postcodeController.text.trim(),
          if (floorsController.text.trim().isNotEmpty)
            "floorsInBuilding": floorsController.text.trim(),
          if (formPropertyType.value != null && formPropertyType.value!.id.isNotEmpty)
            "propertyType": formPropertyType.value!.id,
          "isHmo": isHmo.value,
          if (yearBuiltController.text.trim().isNotEmpty)
            "yearBuilt": yearBuiltController.text.trim(),
          if (formDatePurchased.value != null || tryParseDate(datePurchasedController.text) != null)
            "datePurchased": formDatePurchased.value != null
                ? _formatDateForApi(formDatePurchased.value!)
                : datePurchasedController.text.trim(),
          if (valuationController.text.trim().isNotEmpty)
            "valuation": num.tryParse(valuationController.text.trim()) ?? 0,
          if (formValuationDate.value != null || tryParseDate(valuationDateController.text) != null)
            "valuationDate": formValuationDate.value != null
                ? _formatDateForApi(formValuationDate.value!)
                : valuationDateController.text.trim(),
          if (formEpcRating.value != null)
            "epcRating": formEpcRating.value!.value,
          if (formEpcExpiry.value != null || tryParseDate(epcExpiryController.text) != null)
            "epcExpireDate": formEpcExpiry.value != null
                ? _formatDateForApi(formEpcExpiry.value!)
                : epcExpiryController.text.trim(),
          if (formInsuranceRenewal.value != null || tryParseDate(insuranceRenewalController.text) != null)
            "insuranceRenewal": formInsuranceRenewal.value != null
                ? _formatDateForApi(formInsuranceRenewal.value!)
                : insuranceRenewalController.text.trim(),
          if (formCouncilTaxBand.value != null)
            "councilTax": formCouncilTaxBand.value!.value,
          if (notesController.text.trim().isNotEmpty)
            "buildingNotes": notesController.text.trim(),
        });
      }

      final List<Map<String, String>> files = [];
      // Only attach photos when creating — edit photos via View all.
      if (!isEditing) {
        for (var path in formPhotoPaths) {
          if (!path.startsWith('http://') &&
              !path.startsWith('https://') &&
              !path.startsWith('/uploads')) {
            files.add({
              'name': 'propertyPhotos',
              'image': path,
            });
          }
        }
      }

      if (isEditing && propertyData.isEmpty && files.isEmpty) {
        AppSnackBar.error("No changes made to update");
        isSubmitting.value = false;
        return;
      }

      final Map<String, dynamic> body = {};
      if (propertyData.isNotEmpty) {
        body['data'] = jsonEncode(propertyData);
      }

      final url = isEditing && editingProperty.value != null
          ? "${AppApiUrl.instance.properties}/${editingProperty.value!.id}"
          : AppApiUrl.instance.properties;
      final method = isEditing ? "PATCH" : "POST";

      final response = await ApiServices.instance.multipartImage(
        url,
        method: method,
        body: body,
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEditing
                ? 'Property updated successfully'
                : 'Property created successfully');
        Get.back();
        AppSnackBar.success(message);
        await fetchProperties();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("submitProperty", e);
    } finally {
      isSubmitting.value = false;
    }
  }

  void confirmDeleteProperty(PropertyModel property) {
    ConfirmActionDialog.show(
      title: ConstString.removeProperty,
      message: 'Remove ${property.name}? This cannot be undone.',
      confirmLabel: ConstString.remove,
      onConfirm: () => deleteProperty(property.id),
    );
  }

  Future<void> deleteProperty(String id) async {
    try {
      final response = await ApiServices.instance.deleteServices(
        url: "${AppApiUrl.instance.properties}/$id",
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        properties.removeWhere((p) => p.id == id);
        final message = response['message']?.toString() ?? 'Property removed successfully';
        AppSnackBar.success(message);
        await fetchProperties();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("deleteProperty", e);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    postcodeController.dispose();
    floorsController.dispose();
    yearBuiltController.dispose();
    valuationController.dispose();
    datePurchasedController.dispose();
    valuationDateController.dispose();
    epcExpiryController.dispose();
    insuranceRenewalController.dispose();
    totalSizeController.dispose();
    alarmCodeController.dispose();
    notesController.dispose();
    super.onClose();
  }
}