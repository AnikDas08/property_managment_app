// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/controller/maintenance_controller.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../utils/phone_dialer.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../models/property_model.dart';
import '../../../DrawerAllScreen/Contractors/controller/contractors_controller.dart';
import '../model/contractor_model.dart';
import '../model/maintenance_issue_model.dart';
import '../model/maintenance_property_model.dart';

class MaintenanceController extends GetxController {
  // ── List ──
  final RxList<MaintenanceIssueModel> issues = <MaintenanceIssueModel>[].obs;
  final RxString searchQuery = ''.obs;
  final Rx<PropertyModel?> filterProperty = Rx<PropertyModel?>(null);
  final Rx<UnitModel?> filterUnit = Rx<UnitModel?>(null);
  final RxList<UnitModel> filterUnits = <UnitModel>[].obs;
  final RxBool isLoadingFilterUnits = false.obs;
  final RxInt selectedFilterTabIndex = 0.obs;
  final RxBool isLoadingIssues = false.obs;
  final RxInt metaAllCount = 0.obs;
  final RxInt metaTenantReportsCount = 0.obs;
  final RxInt metaMyLogsCount = 0.obs;

  // ── Detail ──
  final Rx<MaintenanceIssueModel?> selectedIssue = Rx<MaintenanceIssueModel?>(null);
  final RxBool isLoadingDetail = false.obs;
  final RxList<ContractorModel> suggestedContractors = <ContractorModel>[].obs;
  final RxBool isLoadingSuggested = false.obs;
  final RxBool isLoadingContractors = false.obs;
  final RxString contractorSearchQuery = ''.obs;

  // ── Reference data ──
  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final RxList<IssueTypeModel> issueTypes = <IssueTypeModel>[].obs;
  final RxList<ContractorModel> contractors = <ContractorModel>[].obs;
  final RxList<UnitModel> formUnits = <UnitModel>[].obs;
  final RxList<CommunalAreaOption> communalAreas = <CommunalAreaOption>[].obs;
  final RxBool isLoadingProperties = false.obs;
  final RxBool isLoadingFormUnits = false.obs;
  final RxBool isLoadingCommunalAreas = false.obs;
  final RxBool isLoadingIssueTypes = false.obs;

  List<ContractorModel> get filteredContractors {
    final q = contractorSearchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return contractors.toList();
    return contractors
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.roleLabel.toLowerCase().contains(q) ||
              (c.companyName?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  // ── Log Issue form ──
  final Rx<PropertyModel?> formProperty = Rx<PropertyModel?>(null);
  final Rx<IssueLocationType> formLocationType = IssueLocationType.unit.obs;
  final Rx<UnitModel?> formUnit = Rx<UnitModel?>(null);
  final Rx<CommunalAreaOption?> formCommunalArea = Rx<CommunalAreaOption?>(null);
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rx<IssueTypeModel?> formIssueType = Rx<IssueTypeModel?>(null);
  final Rx<IssuePriority> formPriority = IssuePriority.medium.obs;
  final RxList<String> mediaPaths = <String>[].obs;
  final isSubmitting = false.obs;
  final canSubmitRx = false.obs;
  final _imagePicker = ImagePicker();

  List<MaintenanceIssueModel> get filteredIssues {
    return issues.where((issue) {
      if (selectedFilterTabIndex.value == 1 && !issue.isTenantReported) return false;
      if (selectedFilterTabIndex.value == 2 && issue.isTenantReported) return false;
      final q = searchQuery.value.trim().toLowerCase();
      if (q.isNotEmpty &&
          !issue.title.toLowerCase().contains(q) &&
          !issue.tenantName.toLowerCase().contains(q) &&
          !issue.unitLabel.toLowerCase().contains(q) &&
          !issue.propertyName.toLowerCase().contains(q) &&
          !issue.refCode.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  int get tenantReportsCount => metaTenantReportsCount.value > 0
      ? metaTenantReportsCount.value
      : issues.where((i) => i.isTenantReported).length;
  int get myLogsCount => metaMyLogsCount.value > 0
      ? metaMyLogsCount.value
      : issues.where((i) => !i.isTenantReported).length;
  int get allCount =>
      metaAllCount.value > 0 ? metaAllCount.value : issues.length;

  @override
  void onInit() {
    super.onInit();
    fetchIssues();
    fetchProperties();
    fetchIssueTypes();
    titleController.addListener(_validate);
    descriptionController.addListener(_validate);
    ever(formProperty, (_) => _validate());
    ever(formLocationType, (_) => _validate());
    ever(formUnit, (_) => _validate());
    ever(formCommunalArea, (_) => _validate());
    ever(formIssueType, (_) => _validate());
  }

  void _validate() {
    final locationValid = formLocationType.value == IssueLocationType.unit
        ? formUnit.value != null
        : formCommunalArea.value != null;
    canSubmitRx.value = formProperty.value != null &&
        locationValid &&
        titleController.text.trim().isNotEmpty &&
        formIssueType.value != null &&
        descriptionController.text.trim().isNotEmpty;
  }

  Future<void> fetchProperties() async {
    isLoadingProperties.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.properties,
        queryParameters: {'page': 1, 'limit': 100},
      );
      if (response != null && response['success'] == true) {
        final raw = response['data'];
        final list = raw is List
            ? raw
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List
                : const []);
        final parsed = <PropertyModel>[];
        for (final item in list) {
          if (item is! Map) continue;
          try {
            final p = PropertyModel.fromJson(Map<String, dynamic>.from(item));
            if (p.id.isNotEmpty) parsed.add(p);
          } catch (e) {
            errorLog('fetchProperties item', e);
          }
        }
        properties.assignAll(parsed);
        // Keep form selection pointing at a list instance so the dropdown works.
        final selectedId = formProperty.value?.id;
        if (selectedId != null && selectedId.isNotEmpty) {
          PropertyModel? match;
          for (final p in parsed) {
            if (p.id == selectedId) {
              match = p;
              break;
            }
          }
          formProperty.value = match;
        }
      }
    } catch (e) {
      errorLog('fetchProperties', e);
    } finally {
      isLoadingProperties.value = false;
    }
  }

  /// Opens Log Issue with a clean form and fresh property / issue-type lists.
  void openLogIssue() {
    resetForm();
    Get.toNamed(AppRoutes.logIssueScreen);
    fetchProperties();
    fetchIssueTypes();
  }

  Future<void> fetchIssueTypes() async {
    isLoadingIssueTypes.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.appOptions,
        queryParameters: {'type': 'issue_type', 'limit': 100},
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        issueTypes.value = list
            .whereType<Map>()
            .where((e) => e['isActive'] != false)
            .map((e) {
              final id = e['_id']?.toString() ?? e['id']?.toString() ?? '';
              final name = e['name']?.toString() ?? '';
              return IssueTypeModel(
                id: id,
                label: name,
                color: ConstColor.primaryColor,
                bg: ConstColor.infoBg,
              );
            })
            .where((t) => t.id.isNotEmpty && t.label.isNotEmpty)
            .toList();
      }
    } catch (e) {
      errorLog('fetchIssueTypes', e);
    } finally {
      isLoadingIssueTypes.value = false;
    }
  }

  Future<void> onFormPropertyChanged(PropertyModel? property) async {
    // Always store the instance from [properties] so DropdownButton value matches items.
    PropertyModel? matched;
    if (property != null) {
      for (final p in properties) {
        if (p.id == property.id) {
          matched = p;
          break;
        }
      }
      matched ??= property;
    }
    formProperty.value = matched;
    formUnit.value = null;
    formUnits.clear();
    _validate();
    if (matched == null || matched.id.isEmpty) return;
    await fetchFlatsForProperty(matched.id);
  }

  Future<List<UnitModel>> _loadFlatsForProperty(String propertyId) async {
    if (propertyId.isEmpty) return const [];
    final response = await ApiServices.instance.getServices(
      '${AppApiUrl.instance.properties}/$propertyId',
    );
    if (response == null || response['success'] != true) return const [];
    final data = response['data'];
    final flats = <UnitModel>[];
    if (data is Map && data['flats'] is List) {
      for (final item in data['flats'] as List) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['_id']?.toString() ?? map['id']?.toString() ?? '';
        final label =
            map['unitName']?.toString() ?? map['label']?.toString() ?? '';
        if (id.isEmpty) continue;
        flats.add(UnitModel(id: id, label: label));
      }
    }
    return flats;
  }

  Future<void> fetchFlatsForProperty(String propertyId) async {
    if (propertyId.isEmpty) {
      formUnits.clear();
      return;
    }
    isLoadingFormUnits.value = true;
    try {
      formUnits.assignAll(await _loadFlatsForProperty(propertyId));
    } catch (e) {
      errorLog('fetchFlatsForProperty', e);
    } finally {
      isLoadingFormUnits.value = false;
    }
  }

  Future<void> fetchFilterUnitsForProperty(String propertyId) async {
    filterUnits.clear();
    if (propertyId.isEmpty) return;
    isLoadingFilterUnits.value = true;
    try {
      filterUnits.assignAll(await _loadFlatsForProperty(propertyId));
    } catch (e) {
      errorLog('fetchFilterUnitsForProperty', e);
    } finally {
      isLoadingFilterUnits.value = false;
    }
  }

  Future<void> fetchCommunalAreas() async {
    isLoadingCommunalAreas.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.appOptions,
        queryParameters: {'type': 'communal_area', 'limit': 100},
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        communalAreas.value = list
            .whereType<Map>()
            .where((e) => e['isActive'] != false)
            .map((e) => CommunalAreaOption.fromJson(Map<String, dynamic>.from(e)))
            .where((a) => a.id.isNotEmpty && a.name.isNotEmpty)
            .toList();
      }
    } catch (e) {
      errorLog('fetchCommunalAreas', e);
    } finally {
      isLoadingCommunalAreas.value = false;
    }
  }

  Future<void> fetchContractors() async {
    isLoadingContractors.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractors,
        queryParameters: {'page': 1, 'limit': 100},
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        final list = data is List ? data : const [];
        contractors.value = list
            .whereType<Map>()
            .map((e) => ContractorModel.fromJson(Map<String, dynamic>.from(e)))
            .where((c) => c.id.isNotEmpty)
            .toList();
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to load contractors',
        );
      }
    } catch (e) {
      errorLog('fetchContractors', e);
      AppSnackBar.error('Failed to load contractors');
    } finally {
      isLoadingContractors.value = false;
    }
  }

  Future<void> fetchIssueDetail(String id) async {
    if (id.isEmpty) return;
    isLoadingDetail.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.maintenanceById(id),
      );
      if (response != null &&
          response['success'] == true &&
          response['data'] is Map) {
        final parsed = MaintenanceIssueModel.fromJson(
          Map<String, dynamic>.from(response['data'] as Map),
        );
        selectedIssue.value = parsed;
        final index = issues.indexWhere((i) => i.id == parsed.id);
        if (index != -1) issues[index] = parsed;
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to load issue details',
        );
      }
    } catch (e) {
      errorLog('fetchIssueDetail', e);
      AppSnackBar.error('Failed to load issue details');
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> fetchSuggestedContractors(String id) async {
    if (id.isEmpty) return;
    isLoadingSuggested.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.maintenanceSuggestedContractors(id),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<dynamic> list = const [];
        if (data is Map) {
          list = data['suggested'] as List<dynamic>? ??
              data['allSuggested'] as List<dynamic>? ??
              data['allContractors'] as List<dynamic>? ??
              const [];
        } else if (data is List) {
          list = data;
        }
        suggestedContractors.value = list
            .whereType<Map>()
            .map((e) => ContractorModel.fromJson(Map<String, dynamic>.from(e)))
            .where((c) => c.id.isNotEmpty)
            .toList();
      }
    } catch (e) {
      errorLog('fetchSuggestedContractors', e);
    } finally {
      isLoadingSuggested.value = false;
    }
  }

  Future<void> fetchIssues() async {
    isLoadingIssues.value = true;
    try {
      final query = <String, dynamic>{
        'page': 1,
        'limit': 100,
      };
      final propertyId = filterProperty.value?.id;
      if (propertyId != null && propertyId.isNotEmpty) {
        query['property'] = propertyId;
      }
      final flatId = filterUnit.value?.id;
      if (flatId != null && flatId.isNotEmpty) {
        query['flat'] = flatId;
      }

      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.maintenance,
        queryParameters: query,
      );

      if (response != null && response['success'] == true) {
        final dataList = response['data'];
        final list = dataList is List ? dataList : const [];
        issues.value = list
            .whereType<Map>()
            .map((e) => MaintenanceIssueModel.fromJson(Map<String, dynamic>.from(e)))
            .where((i) => i.id.isNotEmpty)
            .toList();

        final meta = response['meta'];
        if (meta is Map) {
          final summary = meta['summary'];
          if (summary is Map) {
            metaAllCount.value = (summary['all'] as num?)?.toInt() ?? 0;
            metaTenantReportsCount.value =
                (summary['tenantReports'] as num?)?.toInt() ?? 0;
            metaMyLogsCount.value = (summary['myLogs'] as num?)?.toInt() ?? 0;
          } else {
            metaAllCount.value = (meta['total'] as num?)?.toInt() ?? issues.length;
          }
        } else {
          metaAllCount.value = issues.length;
          metaTenantReportsCount.value =
              issues.where((i) => i.isTenantReported).length;
          metaMyLogsCount.value =
              issues.where((i) => !i.isTenantReported).length;
        }
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to load maintenance',
        );
      }
    } catch (e) {
      errorLog('fetchIssues', e);
      AppSnackBar.error('Failed to load maintenance');
    } finally {
      isLoadingIssues.value = false;
    }
  }

  void applySearch(String value) => searchQuery.value = value;

  Future<void> selectFilterProperty(PropertyModel? property) async {
    PropertyModel? matched;
    if (property != null) {
      for (final p in properties) {
        if (p.id == property.id) {
          matched = p;
          break;
        }
      }
      matched ??= property;
    }
    filterProperty.value = matched;
    filterUnit.value = null;
    filterUnits.clear();
    if (matched != null && matched.id.isNotEmpty) {
      await fetchFilterUnitsForProperty(matched.id);
    }
    await fetchIssues();
  }

  Future<void> selectFilterUnit(UnitModel? unit) async {
    UnitModel? matched;
    if (unit != null) {
      for (final u in filterUnits) {
        if (u.id == unit.id) {
          matched = u;
          break;
        }
      }
      matched ??= unit;
    }
    filterUnit.value = matched;
    await fetchIssues();
  }

  void selectFilterTab(int index) => selectedFilterTabIndex.value = index;

  List<UnitModel> get availableFilterUnits => filterUnits.toList();

  Future<void> openDetail(MaintenanceIssueModel issue) async {
    selectedIssue.value = issue;
    suggestedContractors.clear();
    Get.toNamed(AppRoutes.maintenanceIssueDetailScreen);
    await Future.wait([
      fetchIssueDetail(issue.id),
      fetchSuggestedContractors(issue.id),
    ]);
  }

  Future<void> openAssignContractor() async {
    contractorSearchQuery.value = '';
    Get.toNamed(AppRoutes.assignContractorScreen);
    await fetchContractors();
  }

  void applyContractorSearch(String value) =>
      contractorSearchQuery.value = value;

  /// Same contractor detail screen as Drawer → Contractors list.
  Future<void> openContractorDetail(ContractorModel contractor) async {
    if (contractor.id.isEmpty) return;
    final contractorsController = Get.isRegistered<ContractorsController>()
        ? Get.find<ContractorsController>()
        : Get.put(ContractorsController());
    await contractorsController.openDetail(contractor);
  }

  final isAssigningContractor = false.obs;

  void assignContractor(ContractorModel contractor) {
    final issue = selectedIssue.value;
    if (issue == null || contractor.id.isEmpty) return;
    ConfirmActionDialog.show(
      title: ConstString.assignContractor,
      message: 'Assign ${contractor.name} to "${issue.title}"?',
      confirmLabel: ConstString.continueLabel,
      confirmColor: ConstColor.primaryColor,
      onConfirm: () => _assignContractor(contractor),
    );
  }

  Future<void> _assignContractor(ContractorModel contractor) async {
    final issue = selectedIssue.value;
    if (issue == null || issue.id.isEmpty || contractor.id.isEmpty) return;
    if (isAssigningContractor.value) return;

    isAssigningContractor.value = true;
    try {
      final notes = issue.description.trim().isNotEmpty
          ? issue.description.trim()
          : issue.title.trim();

      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.maintenanceAssignContractor(issue.id),
        body: {
          'contractor': contractor.id,
          'notes': notes,
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201 ||
              response['data'] != null)) {
        final onAssignList =
            Get.currentRoute == AppRoutes.assignContractorScreen;
        if (onAssignList) Get.back();

        if (response['data'] is Map) {
          final parsed = MaintenanceIssueModel.fromJson(
            Map<String, dynamic>.from(response['data'] as Map),
          );
          selectedIssue.value = parsed;
          final index = issues.indexWhere((i) => i.id == parsed.id);
          if (index != -1) issues[index] = parsed;
        } else {
          final updated = issue.copyWith(
            status: IssueStatus.assigned,
            assignedContractor: contractor,
          );
          selectedIssue.value = updated;
          final index = issues.indexWhere((i) => i.id == issue.id);
          if (index != -1) issues[index] = updated;
        }

        AppSnackBar.success(
          response['message']?.toString() ?? 'Contractor assigned',
        );
        await Future.wait([
          fetchIssueDetail(issue.id),
          fetchIssues(),
        ]);
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to assign contractor',
        );
      }
    } catch (e) {
      errorLog('_assignContractor', e);
      AppSnackBar.error('Failed to assign contractor');
    } finally {
      isAssigningContractor.value = false;
    }
  }

  Future<void> messageAssignedContractor() async {
    final contractor = selectedIssue.value?.assignedContractor;
    if (contractor == null) {
      AppSnackBar.error('Contractor not available for messaging');
      return;
    }
    await ChatNavigator.openChatWithParticipant(
      participantId: contractor.chatParticipantId,
      participantName: contractor.name,
      avatarUrl: contractor.avatarUrl,
    );
  }

  Future<void> callAssignedContractor() async {
    final phone = selectedIssue.value?.assignedContractor?.phone;
    await openPhoneDialer(phone);
  }

  void confirmCancelIssue() {
    final issue = selectedIssue.value;
    if (issue == null) return;
    ConfirmActionDialog.show(
      title: ConstString.cancelIssueTitle,
      message: 'Cancel "${issue.title}"?',
      confirmLabel: ConstString.cancelIssue,
      onConfirm: () => _cancelIssue(issue.id),
    );
  }

  Future<void> _cancelIssue(String id) async {
    if (id.isEmpty) return;
    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.maintenanceCancel(id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        issues.removeWhere((i) => i.id == id);
        selectedIssue.value = null;
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Issue cancelled',
        );
        await fetchIssues();
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to cancel issue',
        );
      }
    } catch (e) {
      errorLog('_cancelIssue', e);
      AppSnackBar.error('Failed to cancel issue');
    }
  }

  void setLocationType(IssueLocationType type) {
    formLocationType.value = type;
    formUnit.value = null;
    formCommunalArea.value = null;
    if (type == IssueLocationType.communal && communalAreas.isEmpty) {
      fetchCommunalAreas();
    }
  }

  Future<void> pickMedia() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        try {
          final file = await _imagePicker.pickImage(
            source: ImageSource.camera,
            imageQuality: 80,
          );
          if (file != null && file.path.isNotEmpty) {
            mediaPaths.add(file.path);
          }
        } catch (e) {
          errorLog('pickMedia camera', e);
          AppSnackBar.error('Failed to open camera');
        }
      },
      onGallery: () async {
        try {
          final files = await _imagePicker.pickMultipleMedia(imageQuality: 80);
          if (files.isNotEmpty) {
            for (final file in files) {
              if (file.path.isNotEmpty) mediaPaths.add(file.path);
            }
            return;
          }
          final single = await _imagePicker.pickMedia(imageQuality: 80);
          if (single != null && single.path.isNotEmpty) {
            mediaPaths.add(single.path);
          }
        } catch (e) {
          try {
            final file = await _imagePicker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (file != null && file.path.isNotEmpty) {
              mediaPaths.add(file.path);
            }
          } catch (e2) {
            errorLog('pickMedia gallery', e2);
            AppSnackBar.error('Failed to open gallery');
          }
        }
      },
    );
  }

  void removeMediaAt(int index) {
    if (index >= 0 && index < mediaPaths.length) {
      mediaPaths.removeAt(index);
    }
  }

  static bool isVideoPath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v') ||
        lower.endsWith('.avi') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm');
  }

  Future<void> submitLogIssue() async {
    if (!canSubmitRx.value || isSubmitting.value) return;

    final property = formProperty.value;
    final issueType = formIssueType.value;
    if (property == null || issueType == null) return;

    final isUnit = formLocationType.value == IssueLocationType.unit;
    if (isUnit && formUnit.value == null) {
      AppSnackBar.error('Please select a unit');
      return;
    }
    if (!isUnit && formCommunalArea.value == null) {
      AppSnackBar.error('Please select a communal area');
      return;
    }

    isSubmitting.value = true;
    try {
      final priorityStr = switch (formPriority.value) {
        IssuePriority.low => 'low',
        IssuePriority.medium => 'medium',
        IssuePriority.high => 'high',
        IssuePriority.urgent => 'urgent',
      };

      final dataMap = <String, dynamic>{
        'issueTitle': titleController.text.trim(),
        'issueType': issueType.id,
        'priority': priorityStr,
        'description': descriptionController.text.trim(),
        'locationType': isUnit ? 'unit' : 'communal',
        'property': property.id,
        'paidBy': 'landlord',
      };

      if (isUnit) {
        dataMap['flat'] = formUnit.value!.id;
      } else {
        dataMap['communalArea'] = formCommunalArea.value!.id;
        dataMap['locationInProperty'] = formCommunalArea.value!.name;
      }

      final body = <String, dynamic>{
        'data': jsonEncode(dataMap),
      };

      final files = <Map<String, String>>[];
      for (final path in mediaPaths) {
        if (path.isNotEmpty && !path.startsWith('assets/')) {
          files.add({'name': 'attachment', 'path': path});
        }
      }

      debugPrint('>>> POST ${AppApiUrl.instance.maintenance} data=$dataMap');

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.maintenance,
        method: 'POST',
        body: body,
        files: files,
      );

      debugPrint('>>> log issue response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201 ||
              response['data'] != null)) {
        resetForm();
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Issue logged successfully',
        );
        await fetchIssues();
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to submit issue',
        );
      }
    } catch (e) {
      errorLog('submitLogIssue', e);
      AppSnackBar.error('Failed to submit issue');
    } finally {
      isSubmitting.value = false;
    }
  }

  void resetForm() {
    formProperty.value = null;
    formLocationType.value = IssueLocationType.unit;
    formUnit.value = null;
    formCommunalArea.value = null;
    formUnits.clear();
    titleController.clear();
    descriptionController.clear();
    formIssueType.value = null;
    formPriority.value = IssuePriority.medium;
    mediaPaths.clear();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}