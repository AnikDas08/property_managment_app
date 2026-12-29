// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/inspections_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../HomeTabAllScreen/Maintenance/controller/maintenance_controller.dart';
import '../../../../HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import '../../controller/property_detail_controller.dart';
import '../../model/property_detail_model.dart';
import '../model/inspection_model.dart';

/// Inspections for the property currently open in Property Detail.
///
/// Backend: /inspections (list, create, single, delete) and
/// /inspections/template/flat/:flatId (room checklist from the flat's Inventory).
class InspectionsController extends GetxController {
  static const String communalLabel = 'Communal Areas';
  static const int maxPhotos = 20; // backend multer limit for inspectionPhotos

  // ── List ──
  final RxList<InspectionRecordModel> inspections = <InspectionRecordModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<InspectionRecordModel?> selectedReport = Rx<InspectionRecordModel?>(null);
  final RxBool isDeleting = false.obs;

  // ── Conduct form ──
  final RxList<InspectionAreaOption> areaOptions = <InspectionAreaOption>[].obs;
  final Rx<InspectionAreaOption?> selectedArea = Rx<InspectionAreaOption?>(null);
  final RxList<RoomChecklistItemModel> checklist = <RoomChecklistItemModel>[].obs;
  final RxBool isLoadingRooms = false.obs;
  final notesController = TextEditingController();
  final RxList<String> attachedPhotos = <String>[].obs; // local file paths
  final RxBool isSaving = false.obs;
  int _templateRequest = 0; // ignores stale template responses when the area changes fast

  int get checkedCount => checklist.where((r) => r.status != RoomCheckStatus.none).length;
  bool get hasDefect => checklist.any((r) => r.status == RoomCheckStatus.defect);

  PropertyDetailController? get _pdc =>
      Get.isRegistered<PropertyDetailController>() ? Get.find<PropertyDetailController>() : null;

  String get propertyId => _pdc?.property.value?.id ?? '';

  @override
  void onInit() {
    super.onInit();
    fetchInspections();
  }

  // ───────────────────────── List ─────────────────────────

  Future<void> fetchInspections() async {
    final pid = propertyId;
    if (pid.isEmpty) {
      inspections.clear();
      return;
    }
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.inspections,
        queryParameters: {'property': pid, 'limit': 100, 'sort': '-inspectionDate'},
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List? ?? [];
        inspections.value = list
            .whereType<Map<String, dynamic>>()
            .map(InspectionRecordModel.fromJson)
            .toList();
      }
    } catch (e) {
      errorLog('InspectionsController.fetchInspections', e);
    } finally {
      isLoading.value = false;
    }
  }

  void openReport(InspectionRecordModel r) {
    selectedReport.value = r;
    Get.toNamed(AppRoutes.inspectionReportScreen);
  }

  void confirmDeleteReport() {
    final r = selectedReport.value;
    if (r == null || r.id.isEmpty) return;
    ConfirmActionDialog.show(
      title: 'Delete Inspection',
      message: 'Are you sure you want to delete this inspection report?',
      confirmLabel: 'Delete',
      onConfirm: () => _deleteReport(r.id),
    );
  }

  Future<void> _deleteReport(String id) async {
    if (isDeleting.value) return;
    isDeleting.value = true;
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.inspectionById(id),
      );
      if (response != null && (response['success'] == true || response['statusCode'] == 200)) {
        inspections.removeWhere((r) => r.id == id);
        Get.back(); // close report screen
        AppSnackBar.success(response['message']?.toString() ?? 'Inspection deleted');
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('InspectionsController.deleteReport', e);
      AppSnackBar.error('Failed to delete inspection');
    } finally {
      isDeleting.value = false;
    }
  }

  // ───────────────────────── Conduct ─────────────────────────

  void openConduct() {
    resetConductForm();
    Get.toNamed(AppRoutes.conductInspectionScreen);
  }

  void resetConductForm() {
    final List<UnitDetailModel> flats = _pdc?.flats.toList() ?? const [];
    areaOptions.value = [
      for (final f in flats)
        if (f.id.isNotEmpty) InspectionAreaOption(flatId: f.id, label: f.label.isEmpty ? 'Flat' : f.label),
      const InspectionAreaOption(label: communalLabel),
    ];
    notesController.clear();
    attachedPhotos.clear();
    selectArea(areaOptions.first);
  }

  void selectArea(InspectionAreaOption? area) {
    selectedArea.value = area;
    checklist.clear();
    if (area != null && !area.isCommunal) {
      _loadTemplate(area.flatId!);
    } else {
      isLoadingRooms.value = false;
    }
  }

  /// Rooms come from the flat's Inventory; status starts unchecked so the
  /// inspector has to actually mark each room.
  Future<void> _loadTemplate(String flatId) async {
    final request = ++_templateRequest;
    isLoadingRooms.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.inspectionTemplate(flatId),
      );
      if (request != _templateRequest) return;
      if (response != null && response['success'] == true) {
        final data = response['data'];
        final list = data is Map ? data['checklistTemplate'] as List? ?? [] : [];
        checklist.value = list
            .whereType<Map<String, dynamic>>()
            .map((e) => RoomChecklistItemModel.fromJson(e, keepStatus: false))
            .where((r) => r.roomName.isNotEmpty)
            .toList();
      }
    } catch (e) {
      errorLog('InspectionsController.loadTemplate', e);
    } finally {
      if (request == _templateRequest) isLoadingRooms.value = false;
    }
  }

  /// Communal areas have no template, and a flat may have no Inventory rooms.
  void addRoom(String name) {
    final n = name.trim();
    if (n.isEmpty) return;
    checklist.add(RoomChecklistItemModel(roomName: n));
  }

  void removeRoom(int index) {
    if (index >= 0 && index < checklist.length) checklist.removeAt(index);
  }

  void setRoomStatus(int index, RoomCheckStatus status) {
    if (index < 0 || index >= checklist.length) return;
    checklist[index].status = status;
    checklist.refresh();
  }

  /// Stored without refresh so typing doesn't rebuild the form.
  void setDefectNote(int index, String text) {
    if (index >= 0 && index < checklist.length) checklist[index].defectNotes = text;
  }

  void markAllPass() {
    for (final r in checklist) {
      r.status = RoomCheckStatus.pass;
    }
    checklist.refresh();
  }

  Future<void> addPhoto() async {
    if (attachedPhotos.length >= maxPhotos) {
      AppSnackBar.error('You can attach up to $maxPhotos photos');
      return;
    }
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) attachedPhotos.add(file.path);
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        final room = maxPhotos - attachedPhotos.length;
        attachedPhotos.addAll(files.take(room).map((f) => f.path));
      },
    );
  }

  void removePhoto(int index) {
    if (index >= 0 && index < attachedPhotos.length) attachedPhotos.removeAt(index);
  }

  /// Opens Maintenance "Log issue" pre-filled for the defect room. The room is
  /// marked "repair logged" only if the issue was actually submitted (the
  /// Maintenance form resets itself on success).
  Future<void> logRepairForDefect(int index) async {
    if (index < 0 || index >= checklist.length) return;
    final room = checklist[index];
    final maintenance = Get.isRegistered<MaintenanceController>()
        ? Get.find<MaintenanceController>()
        : Get.put(MaintenanceController());
    final areaName = selectedArea.value?.label ?? '';
    maintenance.titleController.text = '${room.roomName} issue found during inspection';
    maintenance.descriptionController.text = room.defectNotes.trim().isNotEmpty
        ? room.defectNotes.trim()
        : 'Defect flagged during property inspection in ${room.roomName}${areaName.isEmpty ? '' : ' ($areaName)'}.';
    maintenance.formPriority.value = IssuePriority.high;

    await Get.toNamed(AppRoutes.logIssueScreen);

    if (maintenance.titleController.text.isEmpty && index < checklist.length) {
      checklist[index].repairLogged = true;
      checklist.refresh();
    }
  }

  Future<void> saveInspectionReport() async {
    final area = selectedArea.value;
    final pid = propertyId;
    if (pid.isEmpty || area == null) {
      AppSnackBar.error('Please select a flat or area');
      return;
    }
    if (checklist.any((r) => r.status == RoomCheckStatus.none)) {
      AppSnackBar.error('Please mark every room as Pass, Fair or Defect');
      return;
    }
    if (isSaving.value) return;
    isSaving.value = true;

    try {
      final data = <String, dynamic>{
        'property': pid,
        if (!area.isCommunal) 'flat': area.flatId,
        'isCommunalArea': area.isCommunal,
        'areaName': area.label,
        'inspectionDate': DateTime.now().toUtc().toIso8601String(),
        'roomChecklist': checklist.map((r) => r.toJson()).toList(),
        if (notesController.text.trim().isNotEmpty) 'notes': notesController.text.trim(),
        'status': 'completed',
      };

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.inspections,
        method: 'POST',
        body: {'data': jsonEncode(data)},
        files: attachedPhotos.map((p) => {'name': 'inspectionPhotos', 'image': p}).toList(),
      );

      if (response != null &&
          (response['success'] == true || response['statusCode'] == 200 || response['statusCode'] == 201)) {
        Get.back();
        AppSnackBar.success(response['message']?.toString() ?? 'Inspection report saved');
        await fetchInspections();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('InspectionsController.saveInspectionReport', e);
      AppSnackBar.error('Failed to save inspection report');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }
}
