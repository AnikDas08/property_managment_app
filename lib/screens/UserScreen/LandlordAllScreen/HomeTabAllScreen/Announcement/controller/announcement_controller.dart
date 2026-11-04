// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/controller/announcement_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../constant/const_string.dart';
import '../model/announcement_model.dart';

class AnnouncementController extends GetxController {
  // ── List ──
  final RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  final RxBool isLoadingList = false.obs;
  final RxBool isLoadingDetail = false.obs;
  final RxBool isDeleting = false.obs;

  // ── Detail ──
  final Rx<AnnouncementModel?> selectedAnnouncement =
      Rx<AnnouncementModel?>(null);

  // ── Create form ──
  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final RxList<UnitModel> propertyFlats = <UnitModel>[].obs;
  final RxBool isLoadingProperties = false.obs;
  final RxBool isLoadingFlats = false.obs;
  final Rx<PropertyModel?> selectedProperty = Rx<PropertyModel?>(null);
  final Rx<AnnouncementAudience> audience =
      AnnouncementAudience.entireProperty.obs;
  final RxSet<String> selectedFlatIds = <String>{}.obs;
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final Rx<String?> pickedImagePath = Rx<String?>(null);
  final isSending = false.obs;
  final canSendRx = false.obs;

  bool get allFlatsSelected =>
      availableFlats.isNotEmpty &&
      selectedFlatIds.length == availableFlats.length;

  List<UnitModel> get availableFlats => propertyFlats;

  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
    fetchProperties();
    titleController.addListener(_validate);
    messageController.addListener(_validate);
    ever(selectedProperty, (_) => _validate());
    ever(audience, (_) => _validate());
    ever(selectedFlatIds, (_) => _validate());
  }

  void _validate() {
    final hasProperty = selectedProperty.value != null;
    final hasTitle = titleController.text.trim().isNotEmpty;
    final hasMessage = messageController.text.trim().isNotEmpty;
    final audienceOk = audience.value == AnnouncementAudience.entireProperty ||
        selectedFlatIds.isNotEmpty;
    canSendRx.value = hasProperty && hasTitle && hasMessage && audienceOk;
  }

  Future<void> fetchAnnouncements() async {
    isLoadingList.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.announcements,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        announcements.value = list
            .whereType<Map<String, dynamic>>()
            .map(AnnouncementModel.fromJson)
            .toList();
      }
    } catch (e) {
      errorLog('fetchAnnouncements', e);
    } finally {
      isLoadingList.value = false;
    }
  }

  Future<void> fetchProperties() async {
    isLoadingProperties.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.properties,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        properties.value = list
            .whereType<Map<String, dynamic>>()
            .map(PropertyModel.fromJson)
            .toList();
      }
    } catch (e) {
      errorLog('fetchAnnouncementProperties', e);
    } finally {
      isLoadingProperties.value = false;
    }
  }

  Future<void> fetchFlatsForProperty(String propertyId) async {
    if (propertyId.isEmpty) {
      propertyFlats.clear();
      return;
    }
    isLoadingFlats.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        '${AppApiUrl.instance.properties}/$propertyId',
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        final flats = <UnitModel>[];
        if (data is Map && data['flats'] is List) {
          for (final item in data['flats'] as List) {
            if (item is! Map) continue;
            final id =
                item['_id']?.toString() ?? item['id']?.toString() ?? '';
            final label = item['unitName']?.toString() ??
                item['label']?.toString() ??
                '';
            if (id.isEmpty) continue;
            final tenants = <TenantModel>[];
            if (item['tenant'] is Map) {
              final t = item['tenant'] as Map;
              final name = t['name']?.toString() ?? '';
              if (name.isNotEmpty) {
                tenants.add(
                  TenantModel(
                    id: t['_id']?.toString() ?? t['id']?.toString() ?? '',
                    name: name,
                  ),
                );
              }
            }
            flats.add(UnitModel(id: id, label: label, tenants: tenants));
          }
        }
        propertyFlats.value = flats;
      }
    } catch (e) {
      errorLog('fetchFlatsForProperty', e);
    } finally {
      isLoadingFlats.value = false;
    }
  }

  Future<void> openDetail(AnnouncementModel item) async {
    selectedAnnouncement.value = item;
    Get.toNamed(AppRoutes.announcementDetailScreen);
    await fetchAnnouncementDetail(item.id);
  }

  Future<void> fetchAnnouncementDetail(String id) async {
    if (id.isEmpty) return;
    isLoadingDetail.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.announcementById(id),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          selectedAnnouncement.value = AnnouncementModel.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('fetchAnnouncementDetail', e);
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> selectProperty(PropertyModel? property) async {
    selectedProperty.value = property;
    selectedFlatIds.clear();
    audience.value = AnnouncementAudience.entireProperty;
    propertyFlats.clear();
    if (property != null) {
      await fetchFlatsForProperty(property.id);
    }
  }

  void setAudience(AnnouncementAudience value) {
    audience.value = value;
    if (value == AnnouncementAudience.entireProperty) selectedFlatIds.clear();
  }

  void toggleFlat(String flatId) {
    if (selectedFlatIds.contains(flatId)) {
      selectedFlatIds.remove(flatId);
    } else {
      selectedFlatIds.add(flatId);
    }
  }

  void toggleAllFlats() {
    if (allFlatsSelected) {
      selectedFlatIds.clear();
    } else {
      selectedFlatIds.assignAll(availableFlats.map((u) => u.id));
    }
  }

  Future<void> pickImage() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) pickedImagePath.value = file.path;
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (file != null) pickedImagePath.value = file.path;
      },
    );
  }

  void removePickedImage() => pickedImagePath.value = null;

  Future<void> sendAnnouncement() async {
    if (!canSendRx.value || isSending.value) return;
    final property = selectedProperty.value;
    if (property == null) {
      AppSnackBar.error('Please select a property');
      return;
    }

    isSending.value = true;
    try {
      final isEntire =
          audience.value == AnnouncementAudience.entireProperty;
      final Map<String, dynamic> bodyData = {
        'property': property.id,
        'visibilityScope':
            isEntire ? 'entire_property' : 'selected_flats',
        'title': titleController.text.trim(),
        'message': messageController.text.trim(),
      };
      if (!isEntire) {
        bodyData['flats'] = selectedFlatIds.toList();
      }

      final files = <Map<String, String>>[];
      final imagePath = pickedImagePath.value;
      if (imagePath != null &&
          imagePath.isNotEmpty &&
          !imagePath.startsWith('http') &&
          !imagePath.startsWith('/uploads')) {
        files.add({'name': 'image', 'image': imagePath});
      }

      // form-data: data (JSON text) + optional image (file)
      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.announcements,
        method: 'POST',
        body: {'data': jsonEncode(bodyData)},
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            'Announcement sent successfully';
        resetForm();
        await fetchAnnouncements();
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to send announcement');
      }
    } catch (e) {
      errorLog('sendAnnouncement', e);
      AppSnackBar.error('Failed to send announcement');
    } finally {
      isSending.value = false;
    }
  }

  void resetForm() {
    selectedProperty.value = null;
    audience.value = AnnouncementAudience.entireProperty;
    selectedFlatIds.clear();
    propertyFlats.clear();
    titleController.clear();
    messageController.clear();
    pickedImagePath.value = null;
  }

  void openCreate() {
    resetForm();
    fetchProperties();
    Get.toNamed(AppRoutes.createAnnouncementScreen);
  }

  void confirmDeleteAnnouncement(String id) {
    ConfirmActionDialog.show(
      title: ConstString.deleteAnnouncementTitle,
      message: ConstString.deleteAnnouncementMessage,
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteAnnouncement(id),
    );
  }

  Future<void> deleteAnnouncement(String id) async {
    if (id.isEmpty || isDeleting.value) return;
    isDeleting.value = true;
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.announcementById(id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        announcements.removeWhere((a) => a.id == id);
        final message = response['message']?.toString() ??
            'Announcement deleted successfully';
        Get.back();
        AppSnackBar.success(message);
        fetchAnnouncements();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to delete announcement');
      }
    } catch (e) {
      errorLog('deleteAnnouncement', e);
      AppSnackBar.error('Failed to delete announcement');
    } finally {
      isDeleting.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
