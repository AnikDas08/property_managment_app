// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/controller/unit_detail_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../models/property_model.dart';
import '../../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../Properties/controller/properties_controller.dart';
import '../../controller/property_detail_controller.dart';
import '../../model/property_detail_model.dart';
import '../model/unit_profile_model.dart';

class UnitDetailController extends GetxController {
  final Rx<UnitProfileModel?> unit = Rx<UnitProfileModel?>(null);
  final RxInt selectedTabIndex = 0.obs;

  // Property selection
  final Rx<PropertyModel?> selectedProperty = Rx<PropertyModel?>(null);
  final RxString propertyId = ''.obs;
  final RxList<PropertyModel> propertyList = <PropertyModel>[].obs;

  // Add Unit form
  final unitNameController = TextEditingController();
  final rentController = TextEditingController();
  final bedsController = TextEditingController();
  final bathsController = TextEditingController();
  final sqftController = TextEditingController();
  final Rx<int?> formFloorNumber = Rx<int?>(null);
  final floorNoteController = TextEditingController();
  final RxString formUnitTypeStr = 'Apartment'.obs;
  final RxString formFurnishedStr = 'furnished'.obs;
  final RxList<String> formPhotoPaths = <String>[].obs;
  final RxInt formCoverIndex = 0.obs;
  final canSubmitUnitRx = false.obs;
  final isSubmittingUnit = false.obs;

  // Legacy enum fields kept for backwards compatibility
  final Rx<String?> formFloor = Rx<String?>(null);
  final Rx<UnitTypeOption> formUnitType = UnitTypeOption.sameAsBuilding.obs;
  final Rx<FurnishedOption> formFurnished = FurnishedOption.notSet.obs;

  // Keys & Access
  final RxList<UnitKeySetModel> keySetsRx = <UnitKeySetModel>[].obs;
  final keyTypeController = TextEditingController();
  final keyQuantityController = TextEditingController();
  final keyLocationController = TextEditingController();
  final keyHeldByController = TextEditingController();
  final Rx<UnitKeySetModel?> editingKeySet = Rx<UnitKeySetModel?>(null);

  int get totalKeySets => keySetsRx.length;
  int get totalKeyQuantity => keySetsRx.fold(0, (s, k) => s + k.quantity);
  int get issuedQuantity => keySetsRx.where((k) => !k.isInSafe).fold(0, (s, k) => s + k.quantity);
  int get inSafeQuantity => keySetsRx.where((k) => k.isInSafe).fold(0, (s, k) => s + k.quantity);

  @override
  void onInit() {
    super.onInit();
    _checkCurrentProperty();
    fetchPropertiesForDropdown();
    unitNameController.addListener(_validateUnitForm);
    rentController.addListener(_validateUnitForm);
  }

  void _checkCurrentProperty() {
    if (selectedProperty.value != null) return;

    if (Get.arguments is PropertyModel) {
      final p = Get.arguments as PropertyModel;
      selectedProperty.value = p;
      propertyId.value = p.id;
      return;
    }

    if (Get.arguments is String && (Get.arguments as String).isNotEmpty) {
      propertyId.value = Get.arguments as String;
    }

    if (Get.isRegistered<PropertyDetailController>()) {
      final pdc = Get.find<PropertyDetailController>();
      if (pdc.property.value != null) {
        selectedProperty.value = pdc.property.value;
        propertyId.value = pdc.property.value!.id;
        return;
      }
    }
  }

  void _validateUnitForm() {
    canSubmitUnitRx.value =
        unitNameController.text.trim().isNotEmpty && rentController.text.trim().isNotEmpty;
  }

  Future<void> fetchPropertiesForDropdown() async {
    try {
      if (Get.isRegistered<PropertiesController>()) {
        final pc = Get.find<PropertiesController>();
        if (pc.properties.isNotEmpty) {
          propertyList.value = List.of(pc.properties);
          _syncSelectedProperty();
          return;
        }
      }
      final response = await ApiServices.instance.getServices(AppApiUrl.instance.properties);
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        propertyList.value = list
            .whereType<Map<String, dynamic>>()
            .map((item) => PropertyModel.fromJson(item))
            .toList();
        _syncSelectedProperty();
      }
    } catch (e) {
      errorLog("fetchPropertiesForDropdown", e);
    }
  }

  void _syncSelectedProperty() {
    if (selectedProperty.value == null && propertyId.value.isNotEmpty) {
      selectedProperty.value =
          propertyList.firstWhereOrNull((p) => p.id == propertyId.value);
    }
    if (selectedProperty.value != null &&
        !propertyList.any((p) => p.id == selectedProperty.value!.id)) {
      propertyList.insert(0, selectedProperty.value!);
    }
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  void loadUnit({required String propertyName, required UnitDetailModel unitSummary}) {
    unit.value = UnitProfileModel(
      id: unitSummary.id,
      name: unitSummary.label,
      propertyName: propertyName,
      floorLabel: unitSummary.floorLabel,
      isOccupied: unitSummary.isOccupied,
      beds: 1, baths: 1, sqft: 620,
      furnished: FurnishedOption.furnished,
      unitType: UnitTypeOption.sameAsBuilding,
      monthlyRent: unitSummary.rent,
      depositHeld: unitSummary.rent > 0 ? unitSummary.rent * 1.15 : 0,
      depositScheme: 'TDS',
      leaseStartLabel: '1 Sept 2023',
      leaseEndLabel: '31 Aug 2026',
      agreementType: 'Fixed-term AST',
      paymentScheduleLabel: 'Due 1st of month',
      members: const [
        UnitMemberModel(id: 'm1', name: 'Priya Sharma', roleLabel: 'Lead Member', keySetsSummary: '3 key sets'),
        UnitMemberModel(id: 'm2', name: 'James Chen', roleLabel: 'Member'),
        UnitMemberModel(id: 'm3', name: 'Aisha Khan', roleLabel: 'Member'),
      ],
      contractedRent: unitSummary.rent > 0 ? unitSummary.rent : 2200,
      collectedYtd: 0,
      nextDueAmount: 0,
      paymentLedger: const [
        PaymentLedgerEntryModel(monthLabel: 'May 2026', dateLabel: 'May 2, 2026', typeLabel: 'Rent', amount: 2200, statusLabel: 'Rent'),
        PaymentLedgerEntryModel(monthLabel: 'Jun 2026', dateLabel: 'Jun 2, 2026', typeLabel: 'Rent', amount: 2200, statusLabel: 'Rent'),
        PaymentLedgerEntryModel(monthLabel: 'Jul 2026', dateLabel: 'Due Jul 1, 2026', typeLabel: 'Rent', amount: 2200, statusLabel: 'Rent', isPaid: false),
      ],
      keySets: [
        UnitKeySetModel(id: 'k1', keyType: 'Front entrance key', quantity: 1, locationTag: 'Flat entrance', heldBy: 'Priya Sharma'),
        UnitKeySetModel(id: 'k2', keyType: 'Building electronic fob', quantity: 1, locationTag: 'Lobby', heldBy: 'Priya Sharma'),
      ],
    );
    keySetsRx.value = List.of(unit.value!.keySets);
    selectedTabIndex.value = 0;
  }

  void selectTab(int index) => selectedTabIndex.value = index;
  void openKeysAccess() => Get.toNamed(AppRoutes.keysAccessScreen);

  void startAddKeySet() {
    editingKeySet.value = null;
    keyTypeController.clear();
    keyQuantityController.text = '1';
    keyLocationController.clear();
    keyHeldByController.clear();
    Get.toNamed(AppRoutes.addKeySetScreen);
  }

  void startEditKeySet(UnitKeySetModel k) {
    editingKeySet.value = k;
    keyTypeController.text = k.keyType;
    keyQuantityController.text = '${k.quantity}';
    keyLocationController.text = k.locationTag;
    keyHeldByController.text = k.heldBy;
    Get.toNamed(AppRoutes.editKeySetScreen);
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  void saveKeySet() {
    if (keyTypeController.text.trim().isEmpty) return;
    if (editingKeySet.value != null) {
      final k = editingKeySet.value!;
      k.keyType = keyTypeController.text.trim();
      k.quantity = int.tryParse(keyQuantityController.text.trim()) ?? k.quantity;
      k.locationTag = keyLocationController.text.trim();
      k.heldBy = keyHeldByController.text.trim();
      keySetsRx.refresh();
    } else {
      keySetsRx.add(UnitKeySetModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        keyType: keyTypeController.text.trim(),
        quantity: int.tryParse(keyQuantityController.text.trim()) ?? 1,
        locationTag: keyLocationController.text.trim(),
        heldBy: keyHeldByController.text.trim(),
      ));
    }
    AppSnackBar.success('Key set saved');
    Get.back();
  }

  void deleteKeySet(String id) {
    keySetsRx.removeWhere((k) => k.id == id);
    Get.back();
    AppSnackBar.success('Key set deleted');
  }

  Future<void> addUnitPhoto({required bool forForm}) async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) _appendPhoto(file.path, forForm: forForm);
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isNotEmpty) {
          for (var f in files) {
            _appendPhoto(f.path, forForm: forForm);
          }
        }
      },
    );
  }

  void _appendPhoto(String path, {required bool forForm}) {
    if (forForm) {
      formPhotoPaths.add(path);
    } else {
      final u = unit.value;
      if (u == null) return;
      unit.value = u.copyWith(photoUrls: [...u.photoUrls, path]);
    }
  }

  void removePhoto(int index, {required bool forForm}) {
    if (forForm) {
      if (index >= 0 && index < formPhotoPaths.length) {
        formPhotoPaths.removeAt(index);
      }
    }
  }

  void setCoverPhoto(int index, {required bool forForm}) {
    if (forForm) {
      formCoverIndex.value = index;
    } else {
      final u = unit.value;
      if (u == null) return;
      unit.value = u.copyWith(coverPhotoIndex: index);
    }
  }

  void resetAddUnitForm({PropertyModel? property, String? pId}) {
    if (property != null) {
      selectedProperty.value = property;
      propertyId.value = property.id;
    } else if (pId != null && pId.isNotEmpty) {
      propertyId.value = pId;
      selectedProperty.value = propertyList.firstWhereOrNull((p) => p.id == pId);
    } else {
      selectedProperty.value = null;
      propertyId.value = '';
      _checkCurrentProperty();
    }
    unitNameController.clear();
    rentController.clear();
    bedsController.clear();
    bathsController.clear();
    sqftController.clear();
    formFloorNumber.value = null;
    floorNoteController.clear();
    formUnitTypeStr.value = 'Apartment';
    formFurnishedStr.value = 'furnished';
    formPhotoPaths.clear();
    formCoverIndex.value = 0;
    fetchPropertiesForDropdown();
  }

  Future<void> submitAddUnit() async {
    final targetPropertyId = selectedProperty.value?.id ?? propertyId.value;
    if (targetPropertyId.isEmpty) {
      AppSnackBar.error('Please select a property');
      return;
    }
    if (unitNameController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter unit name');
      return;
    }
    if (rentController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter rent per month');
      return;
    }

    if (isSubmittingUnit.value) return;
    isSubmittingUnit.value = true;

    try {
      final Map<String, dynamic> flatData = {
        "property": targetPropertyId,
        "unitName": unitNameController.text.trim(),
        "rentPerMonth": num.tryParse(rentController.text.trim()) ?? 0,
        if (bedsController.text.trim().isNotEmpty)
          "beds": int.tryParse(bedsController.text.trim()) ?? 0,
        if (bathsController.text.trim().isNotEmpty)
          "baths": int.tryParse(bathsController.text.trim()) ?? 0,
        if (sqftController.text.trim().isNotEmpty)
          "sqft": int.tryParse(sqftController.text.trim()) ?? 0,
        if (formFloorNumber.value != null)
          "floor": formFloorNumber.value!,
        if (floorNoteController.text.trim().isNotEmpty)
          "floorNote": floorNoteController.text.trim(),
        "unitType": formUnitTypeStr.value,
        "furnished": formFurnishedStr.value,
      };

      final List<Map<String, String>> files = [];
      for (var path in formPhotoPaths) {
        if (!path.startsWith('http://') &&
            !path.startsWith('https://') &&
            !path.startsWith('/uploads')) {
          files.add({
            'name': 'flatPhotos',
            'image': path,
          });
        }
      }

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.flats,
        method: "POST",
        body: {
          'data': jsonEncode(flatData),
        },
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'Flat created successfully';
        Get.back();
        AppSnackBar.success(message);

        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
        if (Get.isRegistered<PropertyDetailController>()) {
          Get.find<PropertyDetailController>().fetchFloors();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("submitAddUnit", e);
      AppSnackBar.error('Failed to create flat: $e');
    } finally {
      isSubmittingUnit.value = false;
    }
  }

  @override
  void onClose() {
    unitNameController.dispose();
    rentController.dispose();
    bedsController.dispose();
    bathsController.dispose();
    sqftController.dispose();
    floorNoteController.dispose();
    keyTypeController.dispose();
    keyQuantityController.dispose();
    keyLocationController.dispose();
    keyHeldByController.dispose();
    super.onClose();
  }
}