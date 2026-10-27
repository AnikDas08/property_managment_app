// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/controller/announcement_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../model/announcement_model.dart';
import '../../../../../../models/property_model.dart';

class AnnouncementController extends GetxController {
  // ── List ──
  final RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;

  // ── Detail ──
  final Rx<AnnouncementModel?> selectedAnnouncement = Rx<AnnouncementModel?>(null);

  // ── Create form ──
  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final Rx<PropertyModel?> selectedProperty = Rx<PropertyModel?>(null);
  final Rx<AnnouncementAudience> audience = AnnouncementAudience.entireProperty.obs;
  final RxSet<String> selectedFlatIds = <String>{}.obs;
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final Rx<String?> pickedImagePath = Rx<String?>(null);
  final isSending = false.obs;
  final canSendRx = false.obs;

  bool get allFlatsSelected =>
      availableFlats.isNotEmpty && selectedFlatIds.length == availableFlats.length;

  List<UnitModel> get availableFlats {
    if (selectedProperty.value != null) {
      return selectedProperty.value!.units;
    }
    return properties.expand((p) => p.units).toList();
  }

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
    canSendRx.value = titleController.text.trim().isNotEmpty &&
        messageController.text.trim().isNotEmpty &&
        (audience.value == AnnouncementAudience.entireProperty || selectedFlatIds.isNotEmpty);
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> fetchAnnouncements() async {
    announcements.value = [
      const AnnouncementModel(
        id: '1',
        title: 'Boiler service next week',
        message: 'Heating Co. will access units on Mon 28 Jul, 9-11am. Please ensure someone is home or leave a key with reception.',
        propertyName: '12 Park Lane',
        imageUrl: 'assets/images/announcement_kitchen.png',
        sentToLabel: 'All flats in 12 Park Lane',
        dateTimeLabel: 'Jul 22, 2026 · 15:07',
        audience: AnnouncementAudience.entireProperty,
      ),
      const AnnouncementModel(
        id: '2',
        title: 'Rubbish collection change',
        message: 'Collection day moves to Wednesdays starting next week.',
        propertyName: '45 Queens Road',
        sentToLabel: 'All flats in 45 Queens Road',
        dateTimeLabel: 'Jul 18, 2026',
        audience: AnnouncementAudience.entireProperty,
      ),
      const AnnouncementModel(
        id: '3',
        title: 'Garden maintenance',
        message: 'Gardeners will visit on Jul 16 for seasonal upkeep.',
        propertyName: '88 King Street',
        imageUrl: 'assets/images/announcement_garden.png',
        sentToLabel: 'All flats in 88 King Street',
        dateTimeLabel: 'Jul 15, 2026',
        audience: AnnouncementAudience.entireProperty,
      ),
    ];
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> fetchProperties() async {
    properties.value = const [
      PropertyModel(id: 'p1', name: '12 Park Lane', units: [
        UnitModel(id: 'f1', label: 'Flat 1A'),
        UnitModel(id: 'f2', label: 'Flat 1B'),
        UnitModel(id: 'f3', label: 'Flat 2A', tenants: [TenantModel(id: 't-f3', name: 'Tenant')]),
        UnitModel(id: 'f4', label: 'Flat 2B', tenants: [TenantModel(id: 't-f4', name: 'Tenant')]),
      ]),
      PropertyModel(id: 'p2', name: '45 Queens Road'),
      PropertyModel(id: 'p3', name: '88 King Street'),
      PropertyModel(id: 'p4', name: '15 Victoria Ave'),
    ];
  }

  void openDetail(AnnouncementModel item) {
    selectedAnnouncement.value = item;
    Get.toNamed(AppRoutes.announcementDetailScreen);
  }

  void selectProperty(PropertyModel? property) {
    selectedProperty.value = property;
    selectedFlatIds.clear();
    audience.value = AnnouncementAudience.entireProperty;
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
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) pickedImagePath.value = file.path;
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) pickedImagePath.value = file.path;
      },
    );
  }

  void removePickedImage() => pickedImagePath.value = null;

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> sendAnnouncement() async {
    if (!canSendRx.value) return;
    isSending.value = true;
    await Future.delayed(const Duration(seconds: 1));

    final propertyName = selectedProperty.value?.name ?? 'All Properties';

    final sentToLabel = audience.value == AnnouncementAudience.entireProperty
        ? 'All flats in $propertyName'
        : availableFlats
            .where((u) => selectedFlatIds.contains(u.id))
            .map((u) => u.label)
            .join(', ');

    announcements.insert(
      0,
      AnnouncementModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleController.text.trim(),
        message: messageController.text.trim(),
        propertyName: propertyName,
        imageUrl: pickedImagePath.value,
        sentToLabel: sentToLabel,
        dateTimeLabel: 'Just now',
        audience: audience.value,
      ),
    );

    resetForm();
    isSending.value = false;
    AppSnackBar.success('Announcement sent successfully');
    Get.back();
  }

  void resetForm() {
    selectedProperty.value = null;
    audience.value = AnnouncementAudience.entireProperty;
    selectedFlatIds.clear();
    titleController.clear();
    messageController.clear();
    pickedImagePath.value = null;
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> deleteAnnouncement(String id) async {
    announcements.removeWhere((a) => a.id == id);
    Get.back();
    AppSnackBar.success('Announcement deleted');
  }

  @override
  void onClose() {
    titleController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
