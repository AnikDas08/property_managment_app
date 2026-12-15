// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/records_controller.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../../../../../constant/app_api_url.dart';
import '../../../../../../../constant/const_color.dart';
import '../../../../../../../constant/const_string.dart';
import '../../../../../../../models/property_model.dart';
import '../../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../../service/api/api_service.dart';
import '../../../../../../../service/storage/storage_services.dart';
import '../../../../../../../utils/date_input_formatter.dart';
import '../../../../../../../utils/log_print.dart';
import '../../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../../widget/CustomDateField/custom_date_field.dart';
import '../../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../../widget/text/custom_text.dart';
import '../../controller/property_detail_controller.dart';
import '../model/records_model.dart';

class RecordsController extends GetxController {
  String? propertyId;

  String? get currentPropertyId {
    if (propertyId != null && propertyId!.isNotEmpty) return propertyId;
    if (Get.isRegistered<PropertyDetailController>()) {
      return Get.find<PropertyDetailController>().property.value?.id;
    }
    return null;
  }

  final RxBool isLoadingCompliance = false.obs;
  final RxBool isUploadingCompliance = false.obs;
  final RxBool isDeletingCompliance = false.obs;
  final RxMap<ComplianceType, List<CertificateFileModel>> complianceCerts =
      <ComplianceType, List<CertificateFileModel>>{}.obs;
  final Map<String, ({String? fileName, String? expiryDateLabel, bool? smartReminderEnabled})>
      _localCertMeta = {};
  /// Smart Reminder state per compliance type, from the GET response's
  /// top-level `isReminder`.
  final Map<ComplianceType, bool> _typeReminder = {};
  final RxSet<ComplianceType> togglingReminder = <ComplianceType>{}.obs;
  final RxList<OtherDocumentModel> otherDocuments = <OtherDocumentModel>[].obs;
  final Rx<ComplianceType?> selectedComplianceType = Rx<ComplianceType?>(null);
  final Rx<CertificateFileModel?> selectedCertificate =
      Rx<CertificateFileModel?>(null);

  List<CertificateFileModel> certsFor(ComplianceType type) =>
      complianceCerts[type] ?? const [];
  CertificateFileModel? currentCertFor(ComplianceType type) =>
      certsFor(type).where((c) => c.isCurrent).firstOrNull;
  List<CertificateFileModel> historyFor(ComplianceType type) =>
      certsFor(type).where((c) => !c.isCurrent).toList();

  @override
  void onInit() {
    super.onInit();
    _initDefaultCompliance();
    if (Get.isRegistered<PropertyDetailController>()) {
      final prop = Get.find<PropertyDetailController>().property.value;
      if (prop != null) {
        propertyId = prop.id;
        loadComplianceFromProperty(prop);
      }
    }
    fetchOtherDocuments();
  }

  void _initDefaultCompliance() {
    for (final type in ComplianceType.values) {
      complianceCerts[type] = [];
    }
  }

  /// Load initial compliance data if present in property object
  void loadComplianceFromProperty(PropertyModel? prop) {
    if (prop == null || prop.rawData == null) return;
    final raw = prop.rawData!;
    final complianceRaw = raw['compliance'] ?? raw['compliances'];
    if (complianceRaw == null) return;

    if (complianceRaw is Map<String, dynamic>) {
      complianceRaw.forEach((key, val) {
        final type = _findComplianceType(key);
        if (type != null && val is Map<String, dynamic>) {
          _parseAndStoreTypeData(type, val);
        }
      });
    } else if (complianceRaw is List) {
      for (final item in complianceRaw) {
        if (item is Map<String, dynamic>) {
          final typeStr = item['complianceType']?.toString() ??
              item['type']?.toString() ??
              '';
          final type = _findComplianceType(typeStr);
          if (type != null) {
            _parseAndStoreTypeData(type, item);
          }
        }
      }
    }
  }

  /// GET properties/:id/compliance?complianceType=...
  Future<void> fetchComplianceByType(ComplianceType type) async {
    final propId = currentPropertyId;
    if (propId == null || propId.isEmpty) return;

    isLoadingCompliance.value = true;
    try {
      final url = "${AppApiUrl.instance.properties}/$propId/compliance";
      var response = await ApiServices.instance.getServices(
        url,
        queryParameters: {
          'complianceType': type.apiKey,
        },
      );

      dynamic resData = response != null ? response['data'] : null;

      // Fallback query if resData is null/empty and deleteApiKey differs (e.g. otherDocuments vs other_documents)
      if ((resData == null || (resData is Map && resData.isEmpty)) &&
          type.apiKey != type.deleteApiKey) {
        final fallbackResp = await ApiServices.instance.getServices(
          url,
          queryParameters: {
            'complianceType': type.deleteApiKey,
          },
        );
        if (fallbackResp != null && fallbackResp['data'] != null) {
          response = fallbackResp;
          resData = fallbackResp['data'];
        }
      }

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        if (resData != null) {
          _extractAndStoreComplianceData(type, resData);
        }
      }
    } catch (e) {
      errorLog("fetchComplianceByType", e);
    } finally {
      isLoadingCompliance.value = false;
    }
  }

  void _extractAndStoreComplianceData(ComplianceType type, dynamic resData) {
    dynamic typeData;

    if (resData is Map<String, dynamic> && resData['isReminder'] is bool) {
      _typeReminder[type] = resData['isReminder'] as bool;
    }

    if (resData is List) {
      typeData = resData;
    } else if (resData is Map<String, dynamic>) {
      if (resData['current'] != null ||
          resData['history'] != null ||
          resData['documents'] != null ||
          resData['files'] != null) {
        typeData = resData;
      } else {
        final targetNorm = normalizeComplianceKey(type.apiKey);
        for (final entry in resData.entries) {
          if (normalizeComplianceKey(entry.key) == targetNorm) {
            typeData = entry.value;
            break;
          }
        }

        // Fallback: If only one map entry exists (ignoring isReminder) in resData, that is our requested type's data
        final dataEntries =
            resData.entries.where((e) => e.key != 'isReminder').toList();
        if (typeData == null && dataEntries.length == 1) {
          typeData = dataEntries.first.value;
        }
      }
    }

    if (typeData != null) {
      _parseAndStoreTypeData(type, typeData);
    }
  }

  void _parseAndStoreTypeData(ComplianceType type, dynamic rawData) {
    final List<CertificateFileModel> certList = [];

    if (rawData is Map<String, dynamic>) {
      final currentRaw = rawData['current'];
      if (currentRaw != null) {
        final cert = _createCertFromItem(currentRaw, type, isCurrent: true);
        if (cert != null) certList.add(cert);
      }

      final historyRaw = rawData['history'] ??
          rawData['documents'] ??
          rawData['files'] ??
          rawData['urls'];
      if (historyRaw is List) {
        for (final hItem in historyRaw) {
          final cert = _createCertFromItem(hItem, type, isCurrent: false);
          if (cert != null) certList.add(cert);
        }
      }
    } else if (rawData is List) {
      final list = rawData.reversed.toList();
      bool isFirst = true;
      for (final item in list) {
        final cert = _createCertFromItem(item, type, isCurrent: isFirst);
        if (cert != null) {
          certList.add(cert);
          isFirst = false;
        }
      }
    }

    // If items exist but none is marked current, mark the first one as current
    if (certList.isNotEmpty && !certList.any((c) => c.isCurrent)) {
      certList[0] = certList.first.copyWith(isCurrent: true);
    }

    // The type-level isReminder drives the Smart Reminder switch.
    final typeReminder = _typeReminder[type];
    if (typeReminder != null) {
      for (var i = 0; i < certList.length; i++) {
        certList[i] = certList[i].copyWith(smartReminderEnabled: typeReminder);
      }
    }

    complianceCerts[type] = certList;
    complianceCerts.refresh();
  }

  CertificateFileModel? _createCertFromItem(
    dynamic item,
    ComplianceType type, {
    required bool isCurrent,
  }) {
    if (item == null) return null;

    String fileUrl = '';
    String? dateLabel;
    String? id;
    Map<String, dynamic>? mapData;

    if (item is String) {
      fileUrl = item.trim();
      if (fileUrl.isEmpty) return null;
    } else if (item is Map<String, dynamic>) {
      mapData = item;
      fileUrl = item['certificateUrl']?.toString() ??
          item['url']?.toString() ??
          item['fileUrl']?.toString() ??
          item['path']?.toString() ??
          '';
      id = item['_id']?.toString() ?? item['id']?.toString();
      final dt = item['createdAt']?.toString() ?? item['updatedAt']?.toString();
      if (dt != null && dt.isNotEmpty) {
        dateLabel = _formatIsoDate(dt);
      }
    }

    if (fileUrl.isEmpty) return null;

    final rawFileName = fileUrl.split(RegExp(r'[/\\]')).last;
    String displayFileName = rawFileName;
    final match =
        RegExp(r'-(\d{10,13})\.([a-zA-Z0-9]+)$').firstMatch(rawFileName);
    if (match != null) {
      final millisStr = match.group(1);
      final ext = match.group(2);
      if (millisStr != null) {
        final millis = int.tryParse(millisStr);
        if (millis != null) {
          final dt = DateTime.fromMillisecondsSinceEpoch(millis);
          dateLabel ??=
              '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
        }
      }
      final prefix = rawFileName.substring(0, match.start);
      if (prefix.isNotEmpty && ext != null) {
        displayFileName = '$prefix.$ext';
      }
    }

    try {
      displayFileName = Uri.decodeComponent(displayFileName);
    } catch (_) {}
    displayFileName = displayFileName
        .replaceAll('â€_', "'")
        .replaceAll('â€™', "'")
        .replaceAll('â€"', "-");

    dateLabel ??= isCurrent ? 'Current' : 'History';

    final lower = fileUrl.toLowerCase();
    String sizeLabel = 'Document';
    if (lower.endsWith('.pdf')) {
      sizeLabel = 'PDF Document';
    } else if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      sizeLabel = 'Image Certificate';
    }

    final serverDocName = mapData?['documentName']?.toString().trim() ??
        mapData?['fileName']?.toString().trim();
    if (serverDocName != null && serverDocName.isNotEmpty) {
      displayFileName = serverDocName;
    }

    String? expiryDateLabel;
    final serverExpiry = (mapData?['expiryDate'] ?? mapData?['reminderDate'])
        ?.toString()
        .trim();
    if (serverExpiry != null && serverExpiry.isNotEmpty) {
      final dt = DateTime.tryParse(serverExpiry);
      expiryDateLabel = dt != null
          ? DateInputFormatter.formatDisplay(dt.toLocal())
          : serverExpiry;
    }

    final localMeta = _localCertMeta[fileUrl] ?? _localCertMeta[id ?? ''];
    if (localMeta?.fileName != null && localMeta!.fileName!.isNotEmpty) {
      displayFileName = localMeta.fileName!;
    }
    if (localMeta?.expiryDateLabel != null) {
      expiryDateLabel = localMeta!.expiryDateLabel;
    }
    final reminderEnabled = mapData?['isReminder'] == true;

    return CertificateFileModel(
      id: id ?? fileUrl,
      fileName: displayFileName,
      sizeLabel: sizeLabel,
      dateLabel: dateLabel,
      isCurrent: isCurrent,
      fileUrl: fileUrl,
      expiryDateLabel: expiryDateLabel,
      smartReminderEnabled: reminderEnabled,
      refCertNo: mapData?['refCertNo']?.toString(),
      propertyAddress: mapData?['propertyAddress']?.toString(),
      landlordOwner: mapData?['landlordOwner']?.toString(),
      inspectionDate: mapData?['inspectionDate']?.toString(),
      nextDueDate: mapData?['nextDueDate']?.toString(),
      engineerName: mapData?['engineerName']?.toString(),
      engineerNotes: mapData?['engineerNotes']?.toString(),
      overallOutcome: mapData?['overallOutcome']?.toString(),
    );
  }

  String _formatIsoDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return iso.split('T').first;
    }
  }

  static String normalizeComplianceKey(String key) {
    return key
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[-_\s]'), '')
        .replaceAll('licence', 'license');
  }

  ComplianceType? _findComplianceType(String key) {
    final norm = normalizeComplianceKey(key);
    for (final t in ComplianceType.values) {
      if (normalizeComplianceKey(t.apiKey) == norm ||
          normalizeComplianceKey(t.deleteApiKey) == norm ||
          normalizeComplianceKey(t.name) == norm ||
          normalizeComplianceKey(t.label) == norm) {
        return t;
      }
    }
    return null;
  }

  Future<void> fetchOtherDocuments() async {
    otherDocuments.value = [
      const OtherDocumentModel(
          id: 'od1',
          fileName: 'Lease Agreement Flat 2A.pdf',
          dateLabel: 'Jan 15, 2024',
          categoryLabel: 'Tenancy Agreement',
          isShared: true),
      const OtherDocumentModel(
          id: 'od2',
          fileName: 'EICR Report 2020.pdf',
          dateLabel: 'Aug 2020',
          categoryLabel: 'Electrical Certificate',
          isShared: true),
      const OtherDocumentModel(
          id: 'od3',
          fileName: 'Selective Licensing Certificate.pdf',
          dateLabel: 'Sep 2024',
          categoryLabel: 'Property Licence',
          isShared: true),
      const OtherDocumentModel(
          id: 'od4',
          fileName: 'Legionella Risk Assessment.pdf',
          dateLabel: 'Nov 2024',
          categoryLabel: 'Custom Document',
          isShared: true),
      const OtherDocumentModel(
          id: 'od5',
          fileName: 'Land Registry Title Deed.pdf',
          dateLabel: 'Oct 2023',
          categoryLabel: 'Custom Document'),
      const OtherDocumentModel(
          id: 'od6',
          fileName: 'Building Warranty Certificate.pdf',
          dateLabel: 'Dec 2023',
          categoryLabel: 'Custom Document',
          isShared: true),
    ];
  }

  void openComplianceHub() {
    fetchAllCompliance();
    Get.toNamed(AppRoutes.complianceHubScreen);
  }

  Future<void> fetchAllCompliance() async {
    final propId = currentPropertyId;
    if (propId == null || propId.isEmpty) return;
    for (final type in ComplianceType.values) {
      fetchComplianceByType(type);
    }
  }

  void openCertificateList(ComplianceType type) {
    selectedComplianceType.value = type;
    fetchComplianceByType(type);
    Get.toNamed(AppRoutes.certificateListScreen);
  }

  Future<({String fileName, DateTime? expiryDate, bool reminderEnabled})?>
      _promptComplianceDialog(
    ComplianceType type, {
    required String initialFileName,
    DateTime? initialExpiryDate,
    bool initialReminderEnabled = true,
    bool isEdit = false,
    bool requireDate = false,
  }) async {
    final nameCtrl = TextEditingController(text: initialFileName);
    final Rx<DateTime?> pickedExpiry = Rx<DateTime?>(initialExpiryDate);

    final res = await Get.dialog<
        ({String fileName, DateTime? expiryDate, bool reminderEnabled})>(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Obx(() {
              final exp = pickedExpiry.value;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: type.iconColor.withAlpha(28),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(type.icon, color: type.iconColor, size: 18.sp),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: CustomText(
                          title: isEdit ? 'Edit ${type.label}' : type.label,
                          textSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          textColor: ConstColor.titleColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20.sp,
                          color: ConstColor.bodyColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  CustomTextFormField(
                    fromTitle: 'Document / PDF Name',
                    textController: nameCtrl,
                    hintText: CustomText(
                      title: 'Enter document name',
                      textColor: ConstColor.bodyColor,
                      textSize: 14.sp,
                    ),
                  ),
                  // Smart Reminder on/off lives in the switch beside
                  // CURRENT CERTIFICATE, so this dialog only takes the date.
                  if (type != ComplianceType.otherDocuments) ...[
                    SizedBox(height: 12.h),
                    CustomDateField(
                      label: 'Certificate Expiry Date',
                      date: exp,
                      onDateChanged: (d) => pickedExpiry.value = d,
                    ),
                  ],
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomElevatedButton(
                          onPressed: () => Get.back(),
                          color: Colors.white,
                          elevation: 0,
                          isOutLined: true,
                          outLineColour: ConstColor.dividerColor,
                          child: CustomText(
                            title: ConstString.cancel,
                            textColor: ConstColor.titleColor,
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: CustomElevatedButton(
                          onPressed: () {
                            final editedName = nameCtrl.text.trim();
                            if (editedName.isEmpty) {
                              AppSnackBar.error('Please enter document name');
                              return;
                            }
                            if (requireDate && pickedExpiry.value == null) {
                              AppSnackBar.error(
                                  'Please enter expiry date (DD/MM/YYYY)');
                              return;
                            }
                            Get.back(
                              result: (
                                fileName: editedName,
                                expiryDate: type != ComplianceType.otherDocuments
                                    ? pickedExpiry.value
                                    : null,
                                // Unchanged here; the switch beside CURRENT
                                // CERTIFICATE controls it.
                                reminderEnabled: initialReminderEnabled,
                              ),
                            );
                          },
                          child: CustomText(
                            title: isEdit ? ConstString.saveChanges : 'Upload',
                            textColor: Colors.white,
                            textSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    return res;
  }

  Future<void> editCertificateDetails(
    ComplianceType type,
    CertificateFileModel cert,
  ) async {
    final initialDate = cert.expiryDateLabel != null
        ? DateInputFormatter.tryParse(cert.expiryDateLabel!)
        : null;
    final res = await _promptComplianceDialog(
      type,
      initialFileName: cert.fileName,
      initialExpiryDate: initialDate,
      initialReminderEnabled: cert.smartReminderEnabled,
      isEdit: true,
    );
    if (res == null) return;

    final expiryLabel = res.expiryDate != null
        ? DateInputFormatter.formatDisplay(res.expiryDate!)
        : '';

    final key = cert.fileUrl ?? cert.id;
    _localCertMeta[key] = (
      fileName: res.fileName,
      expiryDateLabel: expiryLabel,
      smartReminderEnabled: res.reminderEnabled,
    );

    final list = List<CertificateFileModel>.of(certsFor(type));
    final idx = list.indexWhere((c) => c.id == cert.id && c.fileUrl == cert.fileUrl);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(
        fileName: res.fileName,
        expiryDateLabel: expiryLabel,
        smartReminderEnabled: res.reminderEnabled,
      );
      complianceCerts[type] = list;
      complianceCerts.refresh();
    }
    AppSnackBar.success('Document details updated');
  }

  Future<void> toggleCurrentCertReminder(
    ComplianceType type,
    CertificateFileModel cert,
    bool enabled,
  ) async {
    final propId = currentPropertyId;
    if (propId == null || propId.isEmpty) {
      AppSnackBar.error('Property details not found');
      return;
    }
    if (togglingReminder.contains(type)) return;

    final previous = _typeReminder[type] ?? cert.smartReminderEnabled;
    _setTypeReminder(type, enabled); // optimistic
    togglingReminder.add(type);
    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.utilsRemindersToggleByType,
        body: {
          'type': type.apiKey,
          'isReminder': enabled,
          'propertyId': propId,
        },
      );
      final ok = response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201);
      if (!ok) {
        _setTypeReminder(type, previous);
        AppSnackBar.error(response?['message']?.toString() ??
            'Could not update Smart Reminder');
      }
    } catch (e) {
      errorLog("toggleCurrentCertReminder", e);
      _setTypeReminder(type, previous);
      AppSnackBar.error('Could not update Smart Reminder');
    } finally {
      togglingReminder.remove(type);
    }
  }

  void _setTypeReminder(ComplianceType type, bool enabled) {
    _typeReminder[type] = enabled;
    complianceCerts[type] = certsFor(type)
        .map((c) => c.copyWith(smartReminderEnabled: enabled))
        .toList();
    complianceCerts.refresh();
  }

  void updateCurrentCertExpiry(
    ComplianceType type,
    CertificateFileModel cert,
    DateTime? expiry,
  ) {
    final expiryLabel =
        expiry != null ? DateInputFormatter.formatDisplay(expiry) : '';
    final key = cert.fileUrl ?? cert.id;
    _localCertMeta[key] = (
      fileName: cert.fileName,
      expiryDateLabel: expiryLabel,
      smartReminderEnabled: cert.smartReminderEnabled,
    );

    final list = List<CertificateFileModel>.of(certsFor(type));
    final idx =
        list.indexWhere((c) => c.id == cert.id && c.fileUrl == cert.fileUrl);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(expiryDateLabel: expiryLabel);
      complianceCerts[type] = list;
      complianceCerts.refresh();
    }
  }

  void openCertificateDetail(CertificateFileModel cert) {
    selectedCertificate.value = cert;
    Get.toNamed(AppRoutes.gasCertificateDetailScreen);
  }

  Future<void> pickAndUploadCertificate(ComplianceType type) async {
    final propId = currentPropertyId;
    if (propId == null || propId.isEmpty) {
      AppSnackBar.error('Property details not found');
      return;
    }

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
      );
      final file = result?.files.firstOrNull;
      if (file == null) return;

      final path = file.path;
      if (path == null || path.isEmpty) {
        AppSnackBar.error('Could not get selected file path');
        return;
      }

      if (isUploadingCompliance.value) return;

      // Every compliance type except Other Documents needs a date after the
      // file is picked; it is sent to the backend as `reminderDate`.
      String uploadFileName = file.name;
      DateTime? reminderDate;
      if (type != ComplianceType.otherDocuments) {
        final res = await _promptComplianceDialog(
          type,
          initialFileName: file.name,
          requireDate: true,
        );
        if (res == null) return; // user cancelled
        reminderDate = res.expiryDate;
        uploadFileName = _withExtension(res.fileName, file.name);
      }

      isUploadingCompliance.value = true;

      final url = "${AppApiUrl.instance.properties}/$propId/compliance";

      final body = {
        'data': jsonEncode({
          'complianceType': type.apiKey,
          if (reminderDate != null) 'reminderDate': _apiDate(reminderDate),
        }),
      };

      final files = [
        {
          'name': 'certificateUrl',
          'image': path,
          'fileName': uploadFileName,
        }
      ];

      final response = await ApiServices.instance.multipartImage(
        url,
        method: "PATCH",
        body: body,
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final msg = response['message']?.toString() ??
            '${type.label} certificate uploaded successfully';
        AppSnackBar.success(msg);

        // Immediate parse from PATCH response if returned
        if (response['data'] is Map<String, dynamic>) {
          final resData = response['data'] as Map<String, dynamic>;
          Map<String, dynamic>? typeData;
          if (resData['current'] != null || resData['history'] != null) {
            typeData = resData;
          } else {
            final targetNorm = normalizeComplianceKey(type.apiKey);
            for (final entry in resData.entries) {
              if (entry.value is Map<String, dynamic> &&
                  normalizeComplianceKey(entry.key) == targetNorm) {
                typeData = entry.value as Map<String, dynamic>;
                break;
              }
            }
            if (typeData == null && resData.length == 1) {
              final firstVal = resData.values.first;
              if (firstVal is Map<String, dynamic>) {
                typeData = firstVal;
              }
            }
          }
          if (typeData != null) {
            _parseAndStoreTypeData(type, typeData);
          }
        }

        // Fetch refreshed current & history certificates directly from GET API
        await fetchComplianceByType(type);

        // Refresh property details in background to sync all data
        if (Get.isRegistered<PropertyDetailController>()) {
          Get.find<PropertyDetailController>().fetchPropertyDetails(propId);
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("pickAndUploadCertificate", e);
      AppSnackBar.error("Failed to upload certificate: $e");
    } finally {
      isUploadingCompliance.value = false;
    }
  }

  /// YYYY-MM-DD, the date format the backend already expects.
  String _apiDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Keeps the original file extension when the user renames the document.
  String _withExtension(String name, String original) {
    final dot = original.lastIndexOf('.');
    if (dot == -1) return name;
    final ext = original.substring(dot);
    return name.toLowerCase().endsWith(ext.toLowerCase()) ? name : '$name$ext';
  }

  Future<void> pickAndUploadOtherDocument(
      {required String categoryLabel}) async {
    await pickAndUploadCertificate(ComplianceType.otherDocuments);
  }

  void deleteOtherDocument(String id) {
    otherDocuments.value = otherDocuments.where((d) => d.id != id).toList();
    AppSnackBar.success('Document removed');
  }

  void deleteCertificate(ComplianceType type, String id) {
    complianceCerts[type] = certsFor(type).where((c) => c.id != id).toList();
    Get.back();
    AppSnackBar.success('Certificate deleted');
  }

  void showImageDialog(String imageUrl, String title) {
    final resolvedUrl = AppApiUrl.resolveImageUrl(imageUrl);
    Get.dialog(
      Scaffold(
        backgroundColor: Colors.black.withAlpha(240),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        body: Center(
          child: InteractiveViewer(
            child: AppImage(
              url: resolvedUrl,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Future<List<int>?> _fetchDocumentBytes(String url) async {
    final resolvedUrl = AppApiUrl.resolveImageUrl(url);
    final candidates = <String>{
      resolvedUrl,
      if (resolvedUrl.contains('/certificateUrl/'))
        resolvedUrl.replaceAll('/certificateUrl/', '/certificate/'),
      if (resolvedUrl.contains('/certificate/'))
        resolvedUrl.replaceAll('/certificate/', '/certificateUrl/'),
    };

    final token = await StorageServices.instance.getToken();
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 25),
      ),
    );

    for (final candidate in candidates) {
      try {
        final resp = await dio.get<List<int>>(
          candidate,
          options: Options(responseType: ResponseType.bytes),
        );
        if (resp.data != null && resp.data!.isNotEmpty) {
          return resp.data;
        }
      } catch (_) {}

      if (token.isNotEmpty) {
        try {
          final resp = await dio.get<List<int>>(
            candidate,
            options: Options(
              responseType: ResponseType.bytes,
              headers: {'Authorization': 'Bearer $token'},
            ),
          );
          if (resp.data != null && resp.data!.isNotEmpty) {
            return resp.data;
          }
        } catch (_) {}
      }
    }
    return null;
  }

  Future<void> openDocument(CertificateFileModel cert) async {
    final url = cert.fileUrl ?? '';
    if (url.isEmpty) {
      AppSnackBar.error('Document URL not found');
      return;
    }

    final lower = url.toLowerCase();
    final isImage = lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp');

    if (isImage) {
      showImageDialog(url, cert.fileName);
      return;
    }

    try {
      AppSnackBar.message('Opening ${cert.fileName}...');
      final bytes = await _fetchDocumentBytes(url);

      if (bytes != null && bytes.isNotEmpty) {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => Uint8List.fromList(bytes),
          name: cert.fileName,
        );
      } else {
        AppSnackBar.error('Could not load document from server');
      }
    } catch (e) {
      errorLog("openDocument", e);
      AppSnackBar.error('Failed to open document: $e');
    }
  }

  Future<void> downloadDocument(CertificateFileModel cert) async {
    final url = cert.fileUrl ?? '';
    if (url.isEmpty) {
      AppSnackBar.error('Document URL not found');
      return;
    }

    try {
      AppSnackBar.message('Downloading ${cert.fileName}...');
      final bytes = await _fetchDocumentBytes(url);

      if (bytes != null && bytes.isNotEmpty) {
        await Printing.sharePdf(
          bytes: Uint8List.fromList(bytes),
          filename: cert.fileName,
        );
        AppSnackBar.success('${cert.fileName} downloaded successfully');
      } else {
        AppSnackBar.error('Could not download document');
      }
    } catch (e) {
      errorLog("downloadDocument", e);
      AppSnackBar.error('Failed to download document: $e');
    }
  }

  void confirmDeleteCertificate(
      ComplianceType type, CertificateFileModel cert) {
    ConfirmActionDialog.show(
      title: 'Delete Document',
      message: 'Are you sure you want to delete ${cert.fileName}?',
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteCertificateApi(type, cert),
    );
  }

  Future<void> deleteCertificateApi(
      ComplianceType type, CertificateFileModel cert) async {
    final propId = currentPropertyId;
    if (propId == null || propId.isEmpty) {
      AppSnackBar.error('Property details not found');
      return;
    }

    String cleanUrl = cert.fileUrl ?? '';
    if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
      final uri = Uri.tryParse(cleanUrl);
      if (uri != null && uri.path.isNotEmpty) {
        cleanUrl = uri.path;
      }
    }
    if (!cleanUrl.startsWith('/') && cleanUrl.startsWith('uploads/')) {
      cleanUrl = '/$cleanUrl';
    }

    if (cleanUrl.isEmpty) {
      AppSnackBar.error('Document URL not found');
      return;
    }

    if (isDeletingCompliance.value) return;
    isDeletingCompliance.value = true;

    try {
      final url = "${AppApiUrl.instance.properties}/$propId/compliance";

      final body = {
        "complianceType": type.deleteApiKey,
        "certificateUrl": cleanUrl,
      };

      final response = await ApiServices.instance.deleteServices(
        url: url,
        body: body,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        AppSnackBar.success(response['message']?.toString() ??
            'Document deleted successfully');

        // Immediately remove locally for responsive UI
        final updatedList = List<CertificateFileModel>.of(certsFor(type))
          ..removeWhere((c) =>
              c.id == cert.id ||
              c.fileUrl == cert.fileUrl ||
              c.fileUrl == cleanUrl ||
              (c.fileUrl != null && c.fileUrl!.endsWith(cleanUrl)));
        complianceCerts[type] = updatedList;
        complianceCerts.refresh();

        // Re-fetch from server to ensure 100% synchronization
        await fetchComplianceByType(type);

        if (Get.isRegistered<PropertyDetailController>()) {
          Get.find<PropertyDetailController>().fetchPropertyDetails(propId);
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("deleteCertificateApi", e);
      AppSnackBar.error('Failed to delete document: $e');
    } finally {
      isDeletingCompliance.value = false;
    }
  }

  void shareDocument(String fileName) =>
      AppSnackBar.message('Sharing $fileName...');

  void notifyComingSoon(String feature) =>
      AppSnackBar.message('$feature is coming soon!');
}
