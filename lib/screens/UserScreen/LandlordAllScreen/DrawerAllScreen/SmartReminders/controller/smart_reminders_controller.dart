// lib/screens/UserScreen/LandlordAllScreen/SmartReminders/controller/smart_reminders_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../PropertiesAllScreen/PropertyDetail/Records/controller/records_controller.dart';
import '../../../PropertiesAllScreen/PropertyDetail/Records/model/records_model.dart';
import '../model/smart_reminder_model.dart';

class SmartRemindersController extends GetxController {
  final RxList<SmartReminderModel> reminders = <SmartReminderModel>[].obs;
  final RxList<PropertyModel> propertyList = <PropertyModel>[].obs;
  final Rx<PropertyModel?> selectedPropertyFilter = Rx<PropertyModel?>(null);
  final RxBool isPropertyScoped = false.obs;
  final RxInt selectedTabIndex = 0.obs; // 0=All 1=Overdue 2=Due Soon
  final Rx<SmartReminderModel?> selectedReminder = Rx<SmartReminderModel?>(null);

  final RxInt summaryAll = 0.obs;
  final RxInt summaryOverdue = 0.obs;
  final RxInt summaryDueSoon = 0.obs;

  final RxBool isLoadingList = false.obs;
  final RxBool isLoadingDetail = false.obs;
  final RxBool isDeleting = false.obs;

  // Add / Edit form
  final titleController = TextEditingController();
  final noteController = TextEditingController();
  final Rx<PropertyModel?> formProperty = Rx<PropertyModel?>(null);
  final Rx<DateTime?> formDueDate = Rx<DateTime?>(null);
  final isSaving = false.obs;
  final RxString formMode = 'add'.obs; // add | edit
  final Rx<SmartReminderModel?> editingReminder = Rx<SmartReminderModel?>(null);

  // Counts always follow the currently loaded list so tabs match visible items
  int get overdueCount =>
      reminders.where((r) => r.category == ReminderCategory.overdue).length;

  int get dueSoonCount =>
      reminders.where((r) => r.category == ReminderCategory.dueSoon).length;

  int get allCount => reminders.length;

  List<SmartReminderModel> get filteredReminders {
    final list = List<SmartReminderModel>.from(reminders);
    if (selectedTabIndex.value == 1) {
      return list
          .where((r) => r.category == ReminderCategory.overdue)
          .toList();
    }
    if (selectedTabIndex.value == 2) {
      return list
          .where((r) => r.category == ReminderCategory.dueSoon)
          .toList();
    }
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is PropertyModel) {
      isPropertyScoped.value = true;
      selectedPropertyFilter.value = Get.arguments as PropertyModel;
    }
    fetchProperties();
    fetchReminders();
  }

  void applyInitialPropertyFilter(PropertyModel? property, {bool scoped = false}) {
    isPropertyScoped.value = scoped && property != null;
    selectedPropertyFilter.value = property;
    fetchReminders(propertyId: property?.id);
  }

  Future<void> fetchProperties() async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.properties,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        propertyList.value = list
            .whereType<Map<String, dynamic>>()
            .map(PropertyModel.fromJson)
            .toList();
      }
    } catch (e) {
      errorLog('fetchSmartReminderProperties', e);
    }
  }

  /// Opened from Property → Records → Smart Reminders:
  ///   GET /utils-reminders/all?propertyId=...  (only this property's reminders)
  /// Opened from anywhere else (drawer, notification, home):
  ///   GET /smart-reminders  (general list, optional propertyId filter)
  Future<void> fetchReminders({String? propertyId}) async {
    isLoadingList.value = true;
    try {
      final id = propertyId ?? selectedPropertyFilter.value?.id;
      final scoped = isPropertyScoped.value && id != null && id.isNotEmpty;
      final response = await ApiServices.instance.getServices(
        scoped
            ? AppApiUrl.instance.utilsRemindersAll
            : AppApiUrl.instance.smartReminders,
        queryParameters:
            (id != null && id.isNotEmpty) ? {'propertyId': id} : null,
      );

      if (response != null && response['success'] == true) {
        final list = _extractList(response['data']);
        reminders.value = list
            .whereType<Map<String, dynamic>>()
            // A compliance reminder switched off (isReminder: false) is hidden.
            .where((m) => m['isReminder'] != false)
            .map(SmartReminderModel.fromJson)
            .toList();

        final meta = response['meta'];
        if (meta is Map && meta['summary'] is Map) {
          final s = meta['summary'] as Map;
          summaryAll.value = (s['all'] as num?)?.toInt() ?? reminders.length;
          summaryOverdue.value = (s['overdue'] as num?)?.toInt() ?? 0;
          summaryDueSoon.value = (s['dueSoon'] as num?)?.toInt() ?? 0;
        } else {
          summaryAll.value = reminders.length;
          summaryOverdue.value = reminders
              .where((r) => r.category == ReminderCategory.overdue)
              .length;
          summaryDueSoon.value = reminders
              .where((r) => r.category == ReminderCategory.dueSoon)
              .length;
        }
      }
    } catch (e) {
      errorLog('fetchReminders', e);
    } finally {
      isLoadingList.value = false;
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      for (final key in const ['items', 'reminders', 'data', 'result']) {
        if (data[key] is List) return data[key] as List;
      }
    }
    return const [];
  }

  /// Reset to the general list (used when opened from outside a property).
  void openGeneral() => applyInitialPropertyFilter(null, scoped: false);

  void selectProperty(PropertyModel? p) {
    selectedPropertyFilter.value = p;
    fetchReminders(propertyId: p?.id);
  }

  void selectTab(int index) => selectedTabIndex.value = index;

  Future<void> openDetail(SmartReminderModel r) async {
    // Compliance reminder (gas_safety, electrical, ...) → open that
    // compliance type's certificate screen instead of the reminder detail.
    final type = r.complianceType;
    if (type != null) {
      _openComplianceScreen(type, r.propertyId ?? selectedPropertyFilter.value?.id);
      return;
    }
    selectedReminder.value = r;
    Get.toNamed(AppRoutes.smartReminderDetailScreen);
    await fetchReminderDetail(r.id);
  }

  void _openComplianceScreen(ComplianceType type, String? propertyId) {
    final records = Get.isRegistered<RecordsController>(tag: 'records')
        ? Get.find<RecordsController>(tag: 'records')
        : Get.put(RecordsController(), tag: 'records');
    if (propertyId != null && propertyId.isNotEmpty) {
      records.propertyId = propertyId;
    }
    if (records.currentPropertyId == null) {
      AppSnackBar.error('Property details not found');
      return;
    }
    records.openCertificateList(type);
  }

  Future<void> fetchReminderDetail(String id) async {
    if (id.isEmpty) return;
    isLoadingDetail.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.smartReminderById(id),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          selectedReminder.value = SmartReminderModel.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('fetchReminderDetail', e);
    } finally {
      isLoadingDetail.value = false;
    }
  }

  void openAdd() {
    formMode.value = 'add';
    editingReminder.value = null;
    titleController.clear();
    noteController.clear();
    formProperty.value = isPropertyScoped.value
        ? selectedPropertyFilter.value
        : null;
    formDueDate.value = null;
    fetchProperties();
    Get.toNamed(AppRoutes.addSmartReminderScreen);
  }

  void openEdit([SmartReminderModel? reminder]) {
    final r = reminder ?? selectedReminder.value;
    if (r == null) return;

    formMode.value = 'edit';
    editingReminder.value = r;
    titleController.text = r.title;
    noteController.text = r.note ?? '';
    formDueDate.value = r.expiryDate;

    PropertyModel? match;
    for (final p in propertyList) {
      if (p.id == r.propertyId) {
        match = p;
        break;
      }
    }
    match ??= (r.propertyId != null && r.propertyId!.isNotEmpty)
        ? PropertyModel(id: r.propertyId!, name: r.propertyName)
        : null;
    formProperty.value = match;

    fetchProperties();
    Get.toNamed(AppRoutes.addSmartReminderScreen);
  }

  Future<void> pickDueDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: formDueDate.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) formDueDate.value = picked;
  }

  String _formatDueDateApi(DateTime date) {
    final utc = DateTime.utc(date.year, date.month, date.day, 10, 0, 0);
    return utc.toIso8601String();
  }

  Future<void> saveReminder() async {
    final title = titleController.text.trim();
    final property = formProperty.value;
    final due = formDueDate.value;

    if (title.isEmpty) {
      AppSnackBar.error('Please enter a title');
      return;
    }
    if (property == null) {
      AppSnackBar.error('Please select a property');
      return;
    }
    if (due == null) {
      AppSnackBar.error('Please select a due date');
      return;
    }
    if (isSaving.value) return;
    isSaving.value = true;

    final body = {
      'title': title,
      'property': property.id,
      'dueDate': _formatDueDateApi(due),
      'note': noteController.text.trim(),
    };

    final isEdit =
        formMode.value == 'edit' && editingReminder.value != null;

    try {
      final response = isEdit
          ? await ApiServices.instance.patchServices(
              url: AppApiUrl.instance
                  .smartReminderById(editingReminder.value!.id),
              body: body,
            )
          : await ApiServices.instance.postServices(
              url: AppApiUrl.instance.smartReminders,
              body: body,
            );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit
                ? 'Smart reminder updated successfully'
                : 'Smart reminder saved successfully');
        await fetchReminders();
        if (isEdit && selectedReminder.value?.id == editingReminder.value?.id) {
          await fetchReminderDetail(editingReminder.value!.id);
        }
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to save smart reminder');
      }
    } catch (e) {
      errorLog('saveReminder', e);
      AppSnackBar.error('Failed to save smart reminder');
    } finally {
      isSaving.value = false;
    }
  }

  void confirmDeleteReminder(String id) {
    ConfirmActionDialog.show(
      title: 'Delete Reminder',
      message: 'Are you sure you want to delete this smart reminder?',
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteReminder(id),
    );
  }

  Future<void> deleteReminder(String id) async {
    if (id.isEmpty || isDeleting.value) return;
    isDeleting.value = true;
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.smartReminderById(id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        reminders.removeWhere((r) => r.id == id);
        final message = response['message']?.toString() ??
            'Smart reminder deleted successfully';
        Get.back();
        AppSnackBar.success(message);
        fetchReminders();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to delete smart reminder');
      }
    } catch (e) {
      errorLog('deleteReminder', e);
      AppSnackBar.error('Failed to delete smart reminder');
    } finally {
      isDeleting.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
