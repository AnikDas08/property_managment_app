// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/inventory_controller.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../controller/property_detail_controller.dart';
import '../model/asset_record_model.dart';
import '../model/inventory_model.dart';

class InventoryController extends GetxController {
  final RxList<FlatFilterModel> flatFilters = <FlatFilterModel>[].obs;
  final Rx<FlatFilterModel?> selectedFlatFilter = Rx<FlatFilterModel?>(null);
  final RxList<RoomModel> allRooms = <RoomModel>[].obs;
  final Rx<RoomModel?> selectedRoom = Rx<RoomModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoadingItems = false.obs;

  // Room form
  final roomNameController = TextEditingController();
  final roomSizeController = TextEditingController();
  final Rx<RoomModel?> editingRoom = Rx<RoomModel?>(null);
  final Rx<FlatFilterModel?> formSelectedFlat = Rx<FlatFilterModel?>(null);
  final RxBool isSavingRoom = false.obs;

  // Item form
  final itemNameController = TextEditingController();
  final itemQuantityController = TextEditingController();
  final RxString itemCondition = 'pass'.obs;
  final Rx<DateTime?> itemPurchasedDate = Rx<DateTime?>(null);
  final Rx<DateTime?> itemWarrantyExpiry = Rx<DateTime?>(null);
  final Rx<String?> itemPhotoPath = Rx<String?>(null);
  final Rx<InventoryItemModel?> editingItem = Rx<InventoryItemModel?>(null);
  final RxBool isSavingItem = false.obs;

  static const List<String> itemConditions = [
    'pass',
    'fail',
    'fair',
    'good',
    'excellent',
  ];

  List<RoomModel> get rooms => allRooms;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    await fetchFlatFilters();
    await fetchRooms();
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
    // Always select the first flat by default
    selectedFlatFilter.value =
        flatFilters.isNotEmpty ? flatFilters.first : null;
  }

  Future<void> fetchRooms() async {
    final flat = selectedFlatFilter.value;
    if (flat == null || flat.id.isEmpty) {
      allRooms.clear();
      return;
    }

    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatRooms(flat.id),
      );

      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        allRooms.value = list
            .whereType<Map<String, dynamic>>()
            .map((json) => _mapRoom(json, fallbackFlatId: flat.id))
            .toList();
      } else {
        allRooms.clear();
      }
    } catch (e) {
      errorLog('fetchRooms', e);
      allRooms.clear();
    } finally {
      isLoading.value = false;
    }
  }

  RoomModel _mapRoom(
    Map<String, dynamic> json, {
    String? fallbackFlatId,
  }) {
    final flat = json['flat'];
    final flatId = flat is Map
        ? flat['_id']?.toString() ?? flat['id']?.toString() ?? ''
        : flat?.toString() ?? '';

    final size = json['roomSize'];
    final sizeLabel = size == null || size.toString().isEmpty
        ? ''
        : '${size.toString()} sq ft';

    return RoomModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['roomName']?.toString() ?? '',
      sizeLabel: sizeLabel,
      flatId: flatId.isNotEmpty ? flatId : (fallbackFlatId ?? ''),
      itemsCount: (json['itemsCount'] as num?)?.toInt() ?? 0,
      items: <InventoryItemModel>[],
    );
  }

  void selectFlatFilter(FlatFilterModel? f) {
    selectedFlatFilter.value = f;
    fetchRooms();
  }

  void openRoomItems(RoomModel room) {
    selectedRoom.value = room;
    Get.toNamed(AppRoutes.roomItemsScreen);
    fetchRoomDetails(room.id);
  }

  Future<void> fetchRoomDetails(String roomId) async {
    isLoadingItems.value = true;
    try {
      // GET /inventory/rooms/:roomId/items
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.inventoryRoomItems(roomId),
      );

      if (response != null &&
          response['success'] == true &&
          response['data'] is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>;

        final current = selectedRoom.value;
        RoomModel mappedRoom;
        if (data['room'] is Map<String, dynamic>) {
          mappedRoom = _mapRoom(
            data['room'] as Map<String, dynamic>,
            fallbackFlatId: current?.flatId ?? selectedFlatFilter.value?.id,
          );
        } else {
          mappedRoom = current ??
              RoomModel(
                id: roomId,
                name: '',
                flatId: selectedFlatFilter.value?.id ?? '',
                items: <InventoryItemModel>[],
              );
        }

        final itemsList = data['items'] as List<dynamic>? ?? [];
        final items = itemsList
            .whereType<Map<String, dynamic>>()
            .map(_mapItemJson)
            .toList();

        mappedRoom.items = items;
        mappedRoom.itemsCount =
            (data['meta'] is Map && data['meta']['total'] != null)
                ? (data['meta']['total'] as num).toInt()
                : items.length;

        selectedRoom.value = mappedRoom;

        final index = allRooms.indexWhere((r) => r.id == roomId);
        if (index >= 0) {
          allRooms[index] = mappedRoom;
          allRooms.refresh();
        }
      }
    } catch (e) {
      errorLog('fetchRoomDetails', e);
    } finally {
      isLoadingItems.value = false;
    }
  }

  InventoryItemModel _mapItemJson(Map<String, dynamic> json) {
    String? photoPath;
    final photos = json['itemPhotos'];
    if (photos is List && photos.isNotEmpty) {
      photoPath = photos.first.toString();
    } else {
      final single = json['itemPhoto']?.toString();
      if (single != null && single.isNotEmpty) photoPath = single;
    }

    return InventoryItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['itemName']?.toString() ?? '',
      photoPath: photoPath,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      condition: json['condition']?.toString() ?? 'pass',
      purchasedDate: json['purchasedDate'] != null
          ? DateTime.tryParse(json['purchasedDate'].toString())
          : null,
      warrantyExpiry: json['warrantyExpiry'] != null
          ? DateTime.tryParse(json['warrantyExpiry'].toString())
          : null,
    );
  }

  void startAddRoom() {
    editingRoom.value = null;
    roomNameController.clear();
    roomSizeController.clear();
    formSelectedFlat.value = selectedFlatFilter.value;
  }

  void startEditRoom(RoomModel r) {
    editingRoom.value = r;
    roomNameController.text = r.name;
    roomSizeController.text = r.sizeLabel.replaceAll(' sq ft', '');
    formSelectedFlat.value = flatFilters.firstWhereOrNull(
      (f) => f.id == r.flatId,
    );
  }

  /// Returns success message, or null on failure.
  Future<String?> saveRoom() async {
    final isEdit = editingRoom.value != null;
    final flat = formSelectedFlat.value;
    final propertyId =
        Get.isRegistered<PropertyDetailController>()
            ? Get.find<PropertyDetailController>().property.value?.id
            : null;

    if (flat == null || flat.id.isEmpty) {
      AppSnackBar.error('Please select a flat');
      return null;
    }
    if (roomNameController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter room name');
      return null;
    }
    if (propertyId == null || propertyId.isEmpty) {
      AppSnackBar.error('Property not found');
      return null;
    }

    if (isSavingRoom.value) return null;
    isSavingRoom.value = true;

    try {
      final sizeText = roomSizeController.text.trim();
      final body = <String, dynamic>{
        'property': propertyId,
        'flat': flat.id,
        'roomName': roomNameController.text.trim(),
        if (sizeText.isNotEmpty)
          'roomSize': num.tryParse(sizeText) ?? sizeText,
      };

      // Create: POST /inventory/rooms
      // Edit:   PATCH /inventory/rooms/:roomId
      final response = isEdit
          ? await ApiServices.instance.patchServices(
              url: AppApiUrl.instance.inventoryRoom(editingRoom.value!.id),
              body: body,
            )
          : await ApiServices.instance.postServices(
              url: AppApiUrl.instance.inventoryRooms,
              body: body,
            );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit
                ? 'Room updated successfully'
                : 'Room added successfully');

        selectedFlatFilter.value = flatFilters.firstWhereOrNull(
              (f) => f.id == flat.id,
            ) ??
            flat;
        await fetchRooms();
        return message;
      }

      if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
      return null;
    } catch (e) {
      errorLog('saveRoom', e);
      AppSnackBar.error(
        isEdit ? 'Failed to update room' : 'Failed to add room',
      );
      return null;
    } finally {
      isSavingRoom.value = false;
    }
  }

  Future<void> deleteRoom(String id) async {
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.inventoryRoom(id),
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        final message =
            response['message']?.toString() ?? 'Room deleted successfully';
        await fetchRooms();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteRoom', e);
      AppSnackBar.error('Failed to delete room');
    }
  }

  Future<void> pickItemPhoto() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) itemPhotoPath.value = file.path;
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (file != null) itemPhotoPath.value = file.path;
      },
    );
  }

  void startAddItem() {
    editingItem.value = null;
    itemNameController.clear();
    itemQuantityController.text = '1';
    itemCondition.value = 'pass';
    itemPurchasedDate.value = null;
    itemWarrantyExpiry.value = null;
    itemPhotoPath.value = null;
  }

  void startEditItem(InventoryItemModel item) {
    editingItem.value = item;
    itemNameController.text = item.name;
    itemPhotoPath.value = item.photoPath;
    itemQuantityController.text = item.quantity.toString();
    itemCondition.value = item.condition.isNotEmpty ? item.condition : 'pass';
    itemPurchasedDate.value = item.purchasedDate;
    itemWarrantyExpiry.value = item.warrantyExpiry;
  }

  Future<void> pickItemDate(
    BuildContext context,
    Rx<DateTime?> target,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: target.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) target.value = picked;
  }

  InventoryItemModel _mapItemFromResponse(
    Map<String, dynamic> data, {
    required String fallbackName,
    String? fallbackPhoto,
    int fallbackQuantity = 1,
    String fallbackCondition = 'pass',
    DateTime? fallbackPurchased,
    DateTime? fallbackWarranty,
  }) {
    String? photoPath = fallbackPhoto;
    final photos = data['itemPhotos'];
    if (photos is List && photos.isNotEmpty) {
      photoPath = photos.first.toString();
    } else {
      final single = data['itemPhoto']?.toString();
      if (single != null && single.isNotEmpty) photoPath = single;
    }

    return InventoryItemModel(
      id: data['_id']?.toString() ?? data['id']?.toString() ?? '',
      name: data['itemName']?.toString() ?? fallbackName,
      photoPath: photoPath,
      quantity: (data['quantity'] as num?)?.toInt() ?? fallbackQuantity,
      condition: data['condition']?.toString() ?? fallbackCondition,
      purchasedDate: data['purchasedDate'] != null
          ? DateTime.tryParse(data['purchasedDate'].toString())
          : fallbackPurchased,
      warrantyExpiry: data['warrantyExpiry'] != null
          ? DateTime.tryParse(data['warrantyExpiry'].toString())
          : fallbackWarranty,
    );
  }

  /// Returns success message, or null on failure.
  Future<String?> saveItem() async {
    final isEdit = editingItem.value != null;
    final room = selectedRoom.value;

    if (itemNameController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter item name');
      return null;
    }
    if (room == null) {
      AppSnackBar.error('Room not found');
      return null;
    }

    final propertyId =
        Get.isRegistered<PropertyDetailController>()
            ? Get.find<PropertyDetailController>().property.value?.id
            : null;
    final flatId = room.flatId;

    if (propertyId == null || propertyId.isEmpty) {
      AppSnackBar.error('Property not found');
      return null;
    }
    if (flatId.isEmpty) {
      AppSnackBar.error('Flat not found');
      return null;
    }

    if (isSavingItem.value) return null;
    isSavingItem.value = true;

    try {
      final quantity =
          int.tryParse(itemQuantityController.text.trim()) ?? 1;

      final Map<String, dynamic> itemData = {
        'property': propertyId,
        'flat': flatId,
        'room': room.id,
        'itemName': itemNameController.text.trim(),
        'quantity': quantity,
        'condition': itemCondition.value,
        if (itemPurchasedDate.value != null)
          'purchasedDate': _fmtApiDateTime(itemPurchasedDate.value!),
        if (itemWarrantyExpiry.value != null)
          'warrantyExpiry': _fmtApiDateTime(itemWarrantyExpiry.value!),
      };

      final List<Map<String, String>> files = [];
      final photo = itemPhotoPath.value;
      if (photo != null &&
          photo.isNotEmpty &&
          !photo.startsWith('http://') &&
          !photo.startsWith('https://') &&
          !photo.startsWith('/uploads') &&
          !photo.startsWith('assets/')) {
        files.add({
          'name': 'itemPhotos',
          'image': photo,
        });
      }

      // Create: POST /inventory/items
      // Edit:   PATCH /inventory/items/:itemId
      final String url = isEdit
          ? AppApiUrl.instance.inventoryItem(editingItem.value!.id)
          : AppApiUrl.instance.inventoryItems;

      final response = await ApiServices.instance.multipartImage(
        url,
        method: isEdit ? 'PATCH' : 'POST',
        body: {
          'data': jsonEncode(itemData),
        },
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit
                ? 'Item updated successfully'
                : 'Item added successfully');

        await fetchRoomDetails(room.id);
        return message;
      }

      if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
      return null;
    } catch (e) {
      errorLog('saveItem', e);
      AppSnackBar.error(
        isEdit ? 'Failed to update item' : 'Failed to add item',
      );
      return null;
    } finally {
      isSavingItem.value = false;
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.inventoryItem(id),
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        final message =
            response['message']?.toString() ?? 'Item deleted successfully';
        final roomId = selectedRoom.value?.id;
        if (roomId != null) {
          await fetchRoomDetails(roomId);
        }
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteItem', e);
      AppSnackBar.error('Failed to delete item');
    }
  }

  String _fmtApiDateTime(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-${day}T00:00:00.000Z';
  }

  @override
  void onClose() {
    roomNameController.dispose();
    roomSizeController.dispose();
    itemNameController.dispose();
    itemQuantityController.dispose();
    super.onClose();
  }
}
