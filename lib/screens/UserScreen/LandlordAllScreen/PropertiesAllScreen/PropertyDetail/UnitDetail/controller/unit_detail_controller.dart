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
import '../../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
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
  /// Free-text floor (e.g. "3", "Ground"); see [_floorValue].
  final floorController = TextEditingController();
  final floorNoteController = TextEditingController();
  final RxString formUnitTypeStr = 'Apartment'.obs;
  final RxString formFurnishedStr = 'furnished'.obs;
  final RxList<String> formPhotoPaths = <String>[].obs;
  final RxInt formCoverIndex = 0.obs;
  final canSubmitUnitRx = false.obs;
  final isSubmittingUnit = false.obs;

  /// Unit type dropdown options (shared by add + edit).
  static const List<String> unitTypeOptions = [
    'Apartment',
    'Flat',
    'Studio',
    'Room',
    'Maisonette',
    'Penthouse',
    'Duplex',
    'House',
    'Other',
  ];

  /// Non-empty while the add-unit form is used to edit an existing flat.
  final RxString editingUnitId = ''.obs;
  bool get isEditingUnit => editingUnitId.value.isNotEmpty;

  /// Raw GET /flats/:id data, used to prefill the edit form.
  Map<String, dynamic> _flatRaw = const {};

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
  final RxBool isLoadingUnit = false.obs;
  final RxBool isSavingKey = false.obs;
  final RxBool isUploadingFlatPhoto = false.obs;
  final RxBool isDeletingFlatPhoto = false.obs;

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

  Future<void> loadUnit({
    required String propertyName,
    required UnitDetailModel unitSummary,
  }) async {
    selectedTabIndex.value = 0;
    isLoadingUnit.value = true;
    unit.value = _emptyProfile(
      id: unitSummary.id,
      name: unitSummary.label,
      propertyName: propertyName,
      floorLabel: unitSummary.floorLabel,
      isOccupied: unitSummary.isOccupied,
      rent: unitSummary.rent,
    );
    await fetchFlatDetails(unitSummary.id, propertyName: propertyName);
    await fetchKeys(unitSummary.id);
    isLoadingUnit.value = false;
  }

  UnitProfileModel _emptyProfile({
    required String id,
    required String name,
    required String propertyName,
    required String floorLabel,
    required bool isOccupied,
    required double rent,
  }) {
    return UnitProfileModel(
      id: id,
      name: name,
      propertyName: propertyName,
      floorLabel: floorLabel,
      isOccupied: isOccupied,
      beds: 0,
      baths: 0,
      sqft: 0,
      furnished: FurnishedOption.notSet,
      unitType: UnitTypeOption.sameAsBuilding,
      monthlyRent: rent,
      depositHeld: 0,
      depositScheme: '',
      leaseStartLabel: '—',
      leaseEndLabel: '—',
      agreementType: '—',
      paymentScheduleLabel: '—',
      members: const [],
      contractedRent: rent,
      collectedYtd: 0,
      nextDueAmount: 0,
      paymentLedger: const [],
      keySets: const [],
    );
  }

  Future<void> fetchFlatDetails(String id, {required String propertyName}) async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatById(id),
      );
      if (response == null || response['success'] != true) return;
      final data = response['data'];
      if (data is! Map<String, dynamic>) return;
      _flatRaw = data;

      final photos = (data['flatPhotos'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList();

      final tenant = data['tenant'];
      final members = <UnitMemberModel>[];
      var occupied = false;
      if (tenant is Map) {
        final name = tenant['name']?.toString() ?? '';
        if (name.isNotEmpty) {
          occupied = tenant['status']?.toString().toLowerCase() != 'inactive';
          final image = tenant['profileImage']?.toString() ?? '';
          members.add(
            UnitMemberModel(
              id: tenant['_id']?.toString() ?? '',
              name: name,
              avatarUrl: image.isEmpty ? null : image,
              roleLabel: (tenant['status']?.toString().toLowerCase() == 'active')
                  ? 'Lead Member'
                  : (tenant['role']?.toString() ?? 'Tenant'),
              keySetsSummary: tenant['email']?.toString(),
            ),
          );
        }
      }

      final floor = data['floor'];
      final floorLabel = floor == null || floor.toString().isEmpty
          ? ''
          : 'Floor $floor';
      final rent = (data['rentPerMonth'] as num?)?.toDouble() ?? 0;
      final property = data['property'];
      final propertyTitle = property is Map
          ? property['propertyName']?.toString() ?? propertyName
          : propertyName;

      unit.value = UnitProfileModel(
        id: data['_id']?.toString() ?? id,
        name: data['unitName']?.toString() ?? unit.value?.name ?? '',
        propertyName: propertyTitle,
        floorLabel: floorLabel,
        isOccupied: occupied,
        photoUrls: photos,
        beds: (data['beds'] as num?)?.toInt() ?? 0,
        baths: (data['baths'] as num?)?.toInt() ?? 0,
        sqft: (data['sqft'] as num?)?.toInt() ?? 0,
        furnished: _mapFurnished(data['furnished']?.toString()),
        unitType: UnitTypeOption.sameAsBuilding,
        unitTypeLabel: data['unitType']?.toString() ?? '',
        floorNote: data['floorNote']?.toString(),
        monthlyRent: rent,
        depositHeld: 0,
        depositScheme: '',
        leaseStartLabel: '—',
        leaseEndLabel: '—',
        agreementType: '—',
        paymentScheduleLabel: '—',
        members: members,
        contractedRent: rent,
        collectedYtd: 0,
        nextDueAmount: occupied ? rent : 0,
        paymentLedger: const [],
        keySets: unit.value?.keySets ?? const [],
      );
    } catch (e) {
      errorLog('fetchFlatDetails', e);
    }
  }

  FurnishedOption _mapFurnished(String? raw) {
    switch (raw?.toLowerCase().replaceAll('_', ' ').trim()) {
      case 'furnished':
        return FurnishedOption.furnished;
      case 'unfurnished':
        return FurnishedOption.unfurnished;
      case 'part furnished':
        return FurnishedOption.partFurnished;
      default:
        return FurnishedOption.notSet;
    }
  }

  Future<void> fetchKeys(String flatId) async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatKeys(flatId),
      );
      if (response == null || response['success'] != true) return;
      final list = response['data'] as List<dynamic>? ?? [];
      final keys = list.whereType<Map<String, dynamic>>().map((json) {
        return UnitKeySetModel(
          id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
          keyType: json['keyType']?.toString() ?? '',
          quantity: (json['quantity'] as num?)?.toInt() ?? 1,
          locationTag: json['location']?.toString() ?? '',
          heldBy: json['heldBy']?.toString() ?? '',
        );
      }).toList();
      keySetsRx.value = keys;
      final current = unit.value;
      if (current != null) {
        unit.value = current.copyWith(keySets: keys);
      }
    } catch (e) {
      errorLog('fetchKeys', e);
    }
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

  Future<void> saveKeySet() async {
    final flatId = unit.value?.id;
    if (flatId == null || flatId.isEmpty) {
      AppSnackBar.error('Flat not found');
      return;
    }
    if (keyTypeController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter key type');
      return;
    }
    if (isSavingKey.value) return;
    isSavingKey.value = true;

    final isEdit = editingKeySet.value != null;
    final body = {
      'keyType': keyTypeController.text.trim(),
      'quantity': int.tryParse(keyQuantityController.text.trim()) ?? 1,
      'location': keyLocationController.text.trim(),
      'heldBy': keyHeldByController.text.trim(),
    };

    try {
      final response = isEdit
          ? await ApiServices.instance.patchServices(
              url: AppApiUrl.instance.flatKey(flatId, editingKeySet.value!.id),
              body: body,
            )
          : await ApiServices.instance.postServices(
              url: AppApiUrl.instance.flatKeys(flatId),
              body: body,
            );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit ? 'Key updated successfully' : 'Key added successfully');
        await fetchKeys(flatId);
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('saveKeySet', e);
      AppSnackBar.error(isEdit ? 'Failed to update key' : 'Failed to add key');
    } finally {
      isSavingKey.value = false;
    }
  }

  Future<void> deleteKeySet(String id) async {
    final flatId = unit.value?.id;
    if (flatId == null || flatId.isEmpty) {
      AppSnackBar.error('Flat not found');
      return;
    }
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.flatKey(flatId, id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        final message =
            response['message']?.toString() ?? 'Key deleted successfully';
        Get.back();
        await fetchKeys(flatId);
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteKeySet', e);
      AppSnackBar.error('Failed to delete key');
    }
  }

  Future<void> addUnitPhoto({required bool forForm}) async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file == null) return;
        if (forForm) {
          _appendPhoto(file.path, forForm: true);
        } else {
          await uploadFlatPhotos([file.path]);
        }
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isEmpty) return;
        if (forForm) {
          for (final f in files) {
            _appendPhoto(f.path, forForm: true);
          }
        } else {
          await uploadFlatPhotos(files.map((f) => f.path).toList());
        }
      },
    );
  }

  void _appendPhoto(String path, {required bool forForm}) {
    if (forForm) {
      formPhotoPaths.add(path);
    }
  }

  Future<void> uploadFlatPhotos(List<String> paths) async {
    final u = unit.value;
    if (u == null || u.id.isEmpty) {
      AppSnackBar.error('Flat not loaded');
      return;
    }
    if (isUploadingFlatPhoto.value) return;
    isUploadingFlatPhoto.value = true;

    try {
      final files = <Map<String, String>>[];
      for (final path in paths) {
        if (!path.startsWith('http://') &&
            !path.startsWith('https://') &&
            !path.startsWith('/uploads')) {
          files.add({'name': 'flatPhotos', 'image': path});
        }
      }
      if (files.isEmpty) {
        AppSnackBar.error('No new image selected');
        return;
      }

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.flatPhotos(u.id),
        method: 'PATCH',
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        AppSnackBar.success(
          response['message']?.toString() ?? 'Flat photo added successfully',
        );

        List<String>? newPhotos;
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          if (data['flatPhotos'] is List) {
            newPhotos = (data['flatPhotos'] as List)
                .map((e) => e.toString())
                .toList();
          } else if (data['photoUrls'] is List) {
            newPhotos = (data['photoUrls'] as List)
                .map((e) => e.toString())
                .toList();
          }
        } else if (data is List) {
          newPhotos = data.map((e) => e.toString()).toList();
        }

        if (newPhotos != null) {
          unit.value = u.copyWith(photoUrls: newPhotos);
        } else {
          await fetchFlatDetails(u.id, propertyName: u.propertyName);
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('uploadFlatPhotos', e);
      AppSnackBar.error('Failed to upload flat photo');
    } finally {
      isUploadingFlatPhoto.value = false;
    }
  }

  void confirmDeleteFlatPhoto(String photoUrl) {
    ConfirmActionDialog.show(
      title: 'Remove Photo',
      message: 'Are you sure you want to remove this flat photo?',
      confirmLabel: 'Delete',
      onConfirm: () => deleteFlatPhoto(photoUrl),
    );
  }

  Future<void> deleteFlatPhoto(String photoUrl) async {
    final u = unit.value;
    if (u == null || u.id.isEmpty) {
      AppSnackBar.error('Flat not loaded');
      return;
    }
    if (isDeletingFlatPhoto.value) return;
    isDeletingFlatPhoto.value = true;

    try {
      var cleanPhotoUrl = photoUrl;
      if (cleanPhotoUrl.startsWith('http://') ||
          cleanPhotoUrl.startsWith('https://')) {
        final uri = Uri.tryParse(cleanPhotoUrl);
        if (uri != null && uri.path.isNotEmpty) {
          cleanPhotoUrl = uri.path;
        }
      }
      if (!cleanPhotoUrl.startsWith('/') &&
          cleanPhotoUrl.startsWith('uploads/')) {
        cleanPhotoUrl = '/$cleanPhotoUrl';
      }

      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.flatPhotos(u.id),
        body: {'photoUrl': cleanPhotoUrl},
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        final updated = List<String>.from(u.photoUrls)
          ..removeWhere(
            (item) =>
                item == photoUrl ||
                item == cleanPhotoUrl ||
                item.endsWith(cleanPhotoUrl) ||
                cleanPhotoUrl.endsWith(item),
          );

        List<String>? newPhotos;
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          if (data['flatPhotos'] is List) {
            newPhotos = (data['flatPhotos'] as List)
                .map((e) => e.toString())
                .toList();
          } else if (data['photoUrls'] is List) {
            newPhotos = (data['photoUrls'] as List)
                .map((e) => e.toString())
                .toList();
          }
        } else if (data is List) {
          newPhotos = data.map((e) => e.toString()).toList();
        }

        unit.value = u.copyWith(photoUrls: newPhotos ?? updated);
        AppSnackBar.success(
          response['message']?.toString() ?? 'Flat photo removed successfully',
        );
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteFlatPhoto', e);
      AppSnackBar.error('Failed to delete flat photo');
    } finally {
      isDeletingFlatPhoto.value = false;
    }
  }

  void removePhoto(int index, {required bool forForm}) {
    if (forForm) {
      if (index >= 0 && index < formPhotoPaths.length) {
        formPhotoPaths.removeAt(index);
      }
      return;
    }
    final u = unit.value;
    if (u == null || index < 0 || index >= u.photoUrls.length) return;
    confirmDeleteFlatPhoto(u.photoUrls[index]);
  }

  void setCoverPhoto(int index, {required bool forForm}) {
    if (forForm) {
      formCoverIndex.value = index;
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
    editingUnitId.value = '';
    unitNameController.clear();
    rentController.clear();
    bedsController.clear();
    bathsController.clear();
    sqftController.clear();
    floorController.clear();
    floorNoteController.clear();
    formUnitTypeStr.value = 'Apartment';
    formFurnishedStr.value = 'furnished';
    formPhotoPaths.clear();
    formCoverIndex.value = 0;
    fetchPropertiesForDropdown();
  }

  /// Typed floor for the API: a whole number is sent as a number (same as the
  /// old dropdown, so the backend keeps accepting it); anything else as text.
  /// Empty → null (field left out of the request).
  Object? _floorValue() {
    final t = floorController.text.trim();
    if (t.isEmpty) return null;
    return int.tryParse(t) ?? t;
  }

  /// Opens the add-unit form in edit mode, prefilled with this flat's data.
  void openEditUnit() {
    final u = unit.value;
    if (u == null || u.id.isEmpty) return;
    final raw = _flatRaw;

    String text(dynamic v) {
      if (v == null) return '';
      if (v is num) return v == v.truncate() ? v.toInt().toString() : v.toString();
      return v.toString();
    }

    editingUnitId.value = u.id;
    unitNameController.text = text(raw['unitName'] ?? u.name);
    rentController.text = text(raw['rentPerMonth'] ?? u.monthlyRent);
    bedsController.text = text(raw['beds']);
    bathsController.text = text(raw['baths']);
    sqftController.text = text(raw['sqft']);
    floorController.text = text(raw['floor']);
    floorNoteController.text = raw['floorNote']?.toString() ?? '';
    final type = raw['unitType']?.toString() ?? '';
    formUnitTypeStr.value = type.isNotEmpty ? type : 'Apartment';
    formFurnishedStr.value = switch (_mapFurnished(raw['furnished']?.toString())) {
      FurnishedOption.unfurnished => 'unfurnished',
      FurnishedOption.partFurnished => 'part_furnished',
      _ => 'furnished',
    };
    formPhotoPaths.clear();
    formCoverIndex.value = 0;
    _validateUnitForm();
    Get.toNamed(AppRoutes.editUnitScreen);
  }

  /// PATCH /flats/:id — same multipart `data` format as create.
  Future<void> _submitEditUnit() async {
    final flatId = editingUnitId.value;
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
        "unitName": unitNameController.text.trim(),
        "rentPerMonth": num.tryParse(rentController.text.trim()) ?? 0,
        if (bedsController.text.trim().isNotEmpty)
          "beds": int.tryParse(bedsController.text.trim()) ?? 0,
        if (bathsController.text.trim().isNotEmpty)
          "baths": int.tryParse(bathsController.text.trim()) ?? 0,
        if (sqftController.text.trim().isNotEmpty)
          "sqft": int.tryParse(sqftController.text.trim()) ?? 0,
        if (_floorValue() != null) "floor": _floorValue(),
        "floorNote": floorNoteController.text.trim(),
        "unitType": formUnitTypeStr.value,
        "furnished": formFurnishedStr.value,
      };

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.flatById(flatId),
        method: "PATCH",
        body: {'data': jsonEncode(flatData)},
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'Flat updated successfully';
        editingUnitId.value = '';
        Get.back();
        AppSnackBar.success(message);

        await fetchFlatDetails(flatId, propertyName: unit.value?.propertyName ?? '');
        if (Get.isRegistered<PropertyDetailController>()) {
          Get.find<PropertyDetailController>().fetchFloors();
        }
        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("submitEditUnit", e);
      AppSnackBar.error('Failed to update flat');
    } finally {
      isSubmittingUnit.value = false;
    }
  }

  Future<void> submitAddUnit() async {
    if (isEditingUnit) return _submitEditUnit();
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
        if (_floorValue() != null) "floor": _floorValue(),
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

  void openInviteMember() {
    final u = unit.value;
    if (u == null) return;

    if (!Get.isRegistered<PropertyDetailController>()) {
      AppSnackBar.error('Unable to open invite tenant');
      return;
    }

    Get.find<PropertyDetailController>().openInviteTenant(
      preselectedUnit: UnitModel(id: u.id, label: u.name),
      preselectedRent: u.monthlyRent,
    );
  }

  void openMemberDetails(UnitMemberModel member) {
    if (!Get.isRegistered<PropertyDetailController>()) {
      AppSnackBar.error('Unable to open tenant details');
      return;
    }

    final pdc = Get.find<PropertyDetailController>();
    final email = member.keySetsSummary ?? '';

    PropertyTenantModel? match;
    for (final t in pdc.tenants) {
      if (t.id == member.id ||
          (email.isNotEmpty && t.email.toLowerCase() == email.toLowerCase())) {
        match = t;
        break;
      }
    }

    match ??= PropertyTenantModel(
      id: member.id,
      name: member.name,
      avatarUrl: member.avatarUrl,
      unitLabel: unit.value?.name ?? '',
      flatId: unit.value?.id,
      rent: unit.value?.monthlyRent ?? 0,
      isActive: member.roleLabel == 'Lead Member',
      email: email,
      status: member.roleLabel == 'Lead Member' ? 'active' : 'pending',
    );

    // Prefer current flat id when opening from unit detail
    if ((match.flatId == null || match.flatId!.isEmpty) &&
        unit.value?.id != null) {
      match = PropertyTenantModel(
        id: match.id,
        name: match.name,
        avatarUrl: match.avatarUrl,
        unitLabel: match.unitLabel,
        flatId: unit.value!.id,
        rent: match.rent,
        isActive: match.isActive,
        email: match.email,
        phone: match.phone,
        emergencyContact: match.emergencyContact,
        address: match.address,
        status: match.status,
        formattedRent: match.formattedRent,
        leaseStartDate: match.leaseStartDate,
        leaseEndDate: match.leaseEndDate,
        securityDeposit: match.securityDeposit,
        advanceRent: match.advanceRent,
        depositProtectionScheme: match.depositProtectionScheme,
        personalMessage: match.personalMessage,
        nidPhoto: match.nidPhoto,
        nidNumber: match.nidNumber,
        dateOfBirth: match.dateOfBirth,
        rawData: match.rawData,
      );
    }

    pdc.openTenantDetails(match);
  }

  @override
  void onClose() {
    unitNameController.dispose();
    rentController.dispose();
    bedsController.dispose();
    bathsController.dispose();
    sqftController.dispose();
    floorNoteController.dispose();
    floorController.dispose();
    keyTypeController.dispose();
    keyQuantityController.dispose();
    keyLocationController.dispose();
    keyHeldByController.dispose();
    super.onClose();
  }
}