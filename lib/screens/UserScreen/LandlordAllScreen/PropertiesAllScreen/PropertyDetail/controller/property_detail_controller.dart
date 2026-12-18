// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/controller/property_detail_controller.dart
import '../../../../../../service/bin/bin_collection_api.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../utils/phone_dialer.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../Properties/controller/properties_controller.dart';
import '../../Properties/model/properties_filter.dart';
import '../Records/controller/records_controller.dart';
import '../Tenant/widget/upload_document_bottom_sheet.dart';
import '../UnitDetail/controller/unit_detail_controller.dart';
import '../model/bin_schedule_model.dart';
import '../model/property_detail_model.dart';
import '../model/service_model.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class PropertyDetailController extends GetxController {
  final Rx<PropertyModel?> property = Rx<PropertyModel?>(null);
  final RxList<String> propertyPhotos = <String>[].obs;
  final RxList<String> floorPlans = <String>[].obs;
  final RxBool isUploadingPropertyPhoto = false.obs;
  final RxBool isDeletingPropertyPhoto = false.obs;
  final RxInt selectedTabIndex = 0.obs;
  final RxBool isLoadingDetails = false.obs;

  final RxList<FloorGroupModel> floors = <FloorGroupModel>[].obs;
  final RxList<UnitDetailModel> flats = <UnitDetailModel>[].obs;
  final Rx<PropertiesFilter> unitFilter = PropertiesFilter.all.obs;
  final RxSet<String> expandedFloors = <String>{}.obs;

  final RxList<PropertyTenantModel> tenants = <PropertyTenantModel>[].obs;
  final Rx<TenantDetailModel?> selectedTenant = Rx<TenantDetailModel?>(null);

  final RxInt statsTotalUnits = 0.obs;
  final RxInt statsOccupied = 0.obs;
  final RxInt statsVacant = 0.obs;
  final RxDouble statsTotalRent = 0.0.obs;
  final RxString statsFormattedTotalRent = ''.obs;

  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final Rx<ServiceModel?> selectedService = Rx<ServiceModel?>(null);
  final Rx<UnitDetailModel?> selectedServicesFlat = Rx<UnitDetailModel?>(null);
  final RxBool isLoadingUtilities = false.obs;
  final Rx<Map<String, dynamic>?> flatUtilitiesData = Rx<Map<String, dynamic>?>(null);
  final RxList<ServiceFieldModel> editingFields = <ServiceFieldModel>[].obs;
  final RxList<BinScheduleModel> editingBins = BinScheduleModel.defaults().obs;
  /// Bins as they were when editing started; used to find which bins changed.
  List<BinScheduleModel> _originalBins = BinScheduleModel.defaults();

  /// Saved bins from GET /bin-collections?propertyId=... (source of truth).
  final RxList<BinScheduleModel> binCollections =
      BinScheduleModel.defaults().obs;
  final RxBool isLoadingBins = false.obs;
  final Rx<String?> editingPhotoPath = Rx<String?>(null);
  final RxList<String> editingPhotoPaths = <String>[].obs;
  final isSavingService = false.obs;
  final isDeletingServicePhoto = false.obs;

  final RxList<KeySetModel> editingKeySets = <KeySetModel>[].obs;
  final RxBool isLoadingTenantKeys = false.obs;
  final RxBool isSavingTenantKeys = false.obs;
  final Rx<KeySetModel?> editingSingleKey = Rx<KeySetModel?>(null);
  /// `add` | `edit` — controls tenant edit-keys form actions
  final RxString tenantKeysFormMode = 'edit'.obs;
  final RxList<TenantNoteModel> tenantNotesRx = <TenantNoteModel>[].obs;
  final noteTextController = TextEditingController();
  final RxBool isLoadingTenantNotes = false.obs;
  final RxBool isSavingTenantNote = false.obs;
  /// `add` | `edit`
  final RxString tenantNotesFormMode = 'add'.obs;
  final Rx<TenantNoteModel?> editingTenantNote = Rx<TenantNoteModel?>(null);
  final RxList<TenantDocumentModel> tenantDocumentsRx = <TenantDocumentModel>[].obs;

  final Rx<UnitModel?> inviteUnit = Rx<UnitModel?>(null);
  final RxBool inviteFlatLocked = false.obs;
  final inviteEmailController = TextEditingController();
  final invitePersonalMessageController = TextEditingController();
  final flatRentController = TextEditingController();
  final RxBool isCustomPassword = false.obs;
  final invitePasswordController = TextEditingController();
  final RxBool isPasswordVisible = false.obs;
  final Rx<DateTime?> leaseStartDate = Rx<DateTime?>(null);
  final Rx<DateTime?> leaseEndDate = Rx<DateTime?>(null);
  final securityDepositController = TextEditingController();
  final advanceRentController = TextEditingController();
  final Rx<DepositScheme?> inviteDepositScheme = Rx<DepositScheme?>(null);
  final protectionReferenceController = TextEditingController();
  final isSendingInvite = false.obs;
  final RxBool isUploadingFloorPlan = false.obs;
  final RxBool isDeletingFloorPlan = false.obs;

  int get totalFloors => floors.length;

  int get totalUnits =>
      statsTotalUnits.value > 0 ? statsTotalUnits.value : flats.length;

  int get occupiedUnits => statsOccupied.value > 0
      ? statsOccupied.value
      : flats.where((u) => u.isOccupied).length;

  int get vacantUnits => statsVacant.value > 0
      ? statsVacant.value
      : (totalUnits - occupiedUnits);

  double get totalRent => statsTotalRent.value > 0
      ? statsTotalRent.value
      : flats.fold(0.0, (sum, f) => sum + f.rent);

  String get formattedTotalRent {
    if (statsFormattedTotalRent.value.isNotEmpty) {
      return statsFormattedTotalRent.value;
    }
    return '£${totalRent.toStringAsFixed(0)}/mo';
  }

  List<UnitDetailModel> get filteredFlats {
    if (unitFilter.value == PropertiesFilter.all) return flats;
    if (unitFilter.value == PropertiesFilter.occupied) {
      return flats.where((u) => u.isOccupied).toList();
    }
    return flats.where((u) => !u.isOccupied).toList();
  }

  List<FloorGroupModel> get filteredFloors {
    if (unitFilter.value == PropertiesFilter.all) return floors;
    return floors
        .map((f) => FloorGroupModel(
              floorLabel: f.floorLabel,
              units: f.units
                  .where((u) => unitFilter.value == PropertiesFilter.occupied ? u.isOccupied : !u.isOccupied)
                  .toList(),
            ))
        .where((f) => f.units.isNotEmpty)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is PropertyModel) {
      property.value = Get.arguments as PropertyModel;
    } else if (Get.arguments is String) {
      fetchPropertyDetails(Get.arguments as String);
    }
    selectedTabIndex.value = 0;
    if (property.value?.id != null && property.value!.id.isNotEmpty) {
      fetchPropertyDetails(property.value!.id);
    }
    fetchServices();
  }

  void setProperty(PropertyModel newProperty) {
    property.value = newProperty;
    propertyPhotos.value = newProperty.photoUrls;
    floorPlans.value = newProperty.floorPlanUrls;
    property.refresh();
    selectedTabIndex.value = 0;
    if (Get.isRegistered<RecordsController>(tag: 'records')) {
      Get.find<RecordsController>(tag: 'records')
        ..propertyId = newProperty.id
        ..loadComplianceFromProperty(newProperty);
    }
    if (newProperty.id.isNotEmpty) {
      fetchPropertyDetails(newProperty.id);
    }
    fetchServices();
  }

  Future<void> fetchPropertyDetails(String id) async {
    if (id.isEmpty) return;
    isLoadingDetails.value = true;
    try {
      final response = await ApiServices.instance
          .getServices("${AppApiUrl.instance.properties}/$id");
      if (response != null &&
          (response['success'] == true || response['statusCode'] == 200)) {
        final data = response['data'] as Map<String, dynamic>? ?? {};

        final newProp = PropertyModel.fromJson(data);
        if (property.value?.id != newProp.id) {
          binCollections.value = BinScheduleModel.defaults();
        }
        property.value = newProp;
        fetchBinCollections();
        propertyPhotos.value = newProp.photoUrls;
        floorPlans.value = newProp.floorPlanUrls;
        property.refresh();

        if (Get.isRegistered<RecordsController>(tag: 'records')) {
          Get.find<RecordsController>(tag: 'records')
            ..propertyId = newProp.id
            ..loadComplianceFromProperty(newProp);
        }

        final List<UnitDetailModel> loadedFlats = [];
        if (data['flats'] is List) {
          for (var item in (data['flats'] as List)) {
            if (item is Map<String, dynamic>) {
              loadedFlats.add(UnitDetailModel.fromJson(item));
            }
          }
        }
        flats.value = loadedFlats;
        updateServicesForSelectedFlat();

        final List<PropertyTenantModel> loadedTenants = [];
        if (data['tenants'] is List) {
          for (var item in (data['tenants'] as List)) {
            if (item is Map<String, dynamic>) {
              loadedTenants.add(PropertyTenantModel.fromJson(item));
            }
          }
        }
        tenants.value = loadedTenants;

        if (data['stats'] is Map<String, dynamic>) {
          final stats = data['stats'] as Map<String, dynamic>;
          statsTotalUnits.value =
              (stats['totalUnits'] as num?)?.toInt() ?? loadedFlats.length;
          statsOccupied.value = (stats['occupied'] as num?)?.toInt() ?? 0;
          statsVacant.value = (stats['vacant'] as num?)?.toInt() ?? 0;
          statsTotalRent.value =
              (stats['totalRent'] as num?)?.toDouble() ?? 0.0;
          statsFormattedTotalRent.value =
              toGbp(stats['formattedTotalRent']?.toString() ?? '');
        } else {
          statsTotalUnits.value = loadedFlats.length;
          statsOccupied.value =
              loadedFlats.where((f) => f.isOccupied).length;
          statsVacant.value =
              loadedFlats.where((f) => !f.isOccupied).length;
          statsTotalRent.value =
              loadedFlats.fold(0.0, (sum, f) => sum + f.rent);
        }
      }
    } catch (e) {
      errorLog("fetchPropertyDetails", e);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  void openAddUnit() {
    final p = property.value;
    final unitController = Get.put(UnitDetailController());
    unitController.resetAddUnitForm(property: p);
    Get.toNamed(AppRoutes.addUnitScreen, arguments: p);
  }

  /// Opens the shared property form in edit mode (PATCH on save).
  Future<void> openEditPropertyInfo() async {
    final p = property.value;
    if (p == null || p.id.isEmpty) return;

    final propertiesController = Get.isRegistered<PropertiesController>()
        ? Get.find<PropertiesController>()
        : Get.put(PropertiesController());

    await propertiesController.openEditProperty(p, infoOnly: true);
    // Refresh this detail screen after returning from the form.
    await fetchPropertyDetails(p.id);
  }

  void selectTab(int index) => selectedTabIndex.value = index;

  void selectUnitFilter(PropertiesFilter filter) => unitFilter.value = filter;

  void toggleFloorExpanded(String floorLabel) {
    expandedFloors.contains(floorLabel)
        ? expandedFloors.remove(floorLabel)
        : expandedFloors.add(floorLabel);
  }

  Future<void> fetchFloors() async {
    final id = property.value?.id;
    if (id != null && id.isNotEmpty) {
      await fetchPropertyDetails(id);
    }
  }

  Future<void> fetchTenants() async {
    final id = property.value?.id;
    if (id != null && id.isNotEmpty) {
      await fetchPropertyDetails(id);
    }
  }

  final RxBool isDownloadingNid = false.obs;

  void openTenantDetails(PropertyTenantModel tenant) {
    String? nidPhoto = tenant.nidPhoto;
    if (nidPhoto == null ||
        nidPhoto.isEmpty ||
        nidPhoto.toLowerCase().contains("null")) {
      nidPhoto = tenant.rawData?['nidPhoto']?.toString() ??
          tenant.rawData?['nidImage']?.toString() ??
          tenant.rawData?['nidUrl']?.toString() ??
          tenant.rawData?['nidProof']?.toString();
    }
    if (nidPhoto != null &&
        (nidPhoto.isEmpty || nidPhoto.toLowerCase().contains("null"))) {
      nidPhoto = null;
    }

    // No static placeholders: anything the tenant hasn't provided stays empty.
    String nidFileName = '';
    if (nidPhoto != null && nidPhoto.isNotEmpty) {
      nidFileName = nidPhoto.split('/').last.split('\\').last;
    }

    selectedTenant.value = TenantDetailModel(
      id: tenant.id,
      fullName: tenant.name,
      avatarUrl: tenant.avatarUrl,
      isActive: tenant.isActive,
      unitLabel: tenant.unitLabel,
      flatId: _resolveTenantFlatId(tenant),
      propertyName: property.value?.name ?? '',
      dateOfBirth: _formatDob(_clean(tenant.dateOfBirth)),
      nid: _clean(tenant.nidNumber),
      email: _clean(tenant.email),
      phone: _clean(tenant.phone),
      emergencyContact: _clean(tenant.emergencyContact),
      address: _clean(tenant.address),
      nidProofFileName: nidFileName,
      nidPhoto: nidPhoto,
      depositSummary: tenant.securityDeposit != null
          ? [
              'Deposited £${tenant.securityDeposit!.toStringAsFixed(0)}',
              if (_clean(tenant.depositProtectionScheme).isNotEmpty)
                _clean(tenant.depositProtectionScheme),
            ].join(' · ')
          : '',
      keysSummary: '',
      buildingInfoSummary:
          '${property.value?.name ?? ''} · ${tenant.unitLabel}',
      documentsCount: 0,
      latestNoteSummary: _clean(tenant.personalMessage).isEmpty
          ? null
          : _clean(tenant.personalMessage),
      latestNoteDateLabel: tenant.leaseStartDate != null
          ? PropertiesController.formatDate(tenant.leaseStartDate!)
          : '',
      leaseAgreement: LeaseAgreementModel(
        documentName: 'Lease Agreement ${tenant.unitLabel}.pdf',
        issuedDate: tenant.leaseStartDate != null
            ? PropertiesController.formatDate(tenant.leaseStartDate!)
            : 'Jan 15, 2024',
        landlordName: property.value?.name ?? 'Landlord',
      ),
      deposit: DepositInfoModel(
        monthlyRent: tenant.rent,
        dueCharges: 0,
        nextMonthLabel: 'Next Month',
        nextMonthAmount: tenant.rent,
        depositAmount: tenant.securityDeposit ?? tenant.rent,
        moveInDate: tenant.leaseStartDate != null
            ? PropertiesController.formatDate(tenant.leaseStartDate!)
            : 'Move-in date',
        scheme: tenant.depositProtectionScheme ?? 'MyDeposits',
        leaseEndsDate: tenant.leaseEndDate != null
            ? PropertiesController.formatDate(tenant.leaseEndDate!)
            : 'Lease end',
      ),
      paymentsHistory: PaymentsHistoryModel(
        lastPayment: tenant.rent,
        lastPaymentDate: 'Recent',
        nextDue: tenant.rent,
        nextDueDate: 'Upcoming',
        depositHeld: tenant.securityDeposit ?? tenant.rent,
        advancePaid: tenant.advanceRent ?? tenant.rent,
        stillDue: const [],
        monthly: const [],
      ),
      keySets: const [],
      notes: const [],
      documents: const [],
    );
    Get.toNamed(AppRoutes.tenantDetailsScreen);
  }

  /// null / "" / "null" → "" (shown as an empty value, never a placeholder).
  static String _clean(String? v) {
    final t = v?.trim() ?? '';
    return t.toLowerCase() == 'null' ? '' : t;
  }

  /// ISO date → "Apr 18, 1992"; other text is shown as-is.
  static String _formatDob(String raw) {
    if (raw.isEmpty) return '';
    final d = DateTime.tryParse(raw);
    return d == null ? raw : PropertiesController.formatDate(d.toLocal());
  }

  String? _resolveTenantFlatId(PropertyTenantModel tenant) {
    if (tenant.flatId != null && tenant.flatId!.isNotEmpty) {
      return tenant.flatId;
    }
    final raw = tenant.rawData;
    if (raw != null) {
      if (raw['flat'] is Map) {
        final id = raw['flat']['_id']?.toString() ??
            raw['flat']['id']?.toString();
        if (id != null && id.isNotEmpty) return id;
      }
      final flatId = raw['flatId']?.toString();
      if (flatId != null && flatId.isNotEmpty) return flatId;
    }
    for (final f in flats) {
      if (f.tenantId == tenant.id) return f.id;
      if (tenant.unitLabel.isNotEmpty &&
          (f.label == tenant.unitLabel ||
              f.displayTitle.contains(tenant.unitLabel))) {
        return f.id;
      }
    }
    return null;
  }

  Future<void> downloadNidDocument(TenantDetailModel tenant) async {
    if (isDownloadingNid.value) return;
    isDownloadingNid.value = true;

    try {
      final photoPath = tenant.nidPhoto;
      final bool hasPhotoPath = photoPath != null &&
          photoPath.isNotEmpty &&
          !photoPath.toLowerCase().contains("null");

      Uint8List? downloadedBytes;
      final String rawFileName = tenant.nidProofFileName.isNotEmpty
          ? tenant.nidProofFileName
          : 'NID_${tenant.fullName.replaceAll(' ', '_')}';

      if (hasPhotoPath) {
        final String fileUrl = AppApiUrl.resolveImageUrl(photoPath);
        // Dedicated Dio without PrettyDioLogger to prevent terminal byte flooding
        try {
          final token = await StorageServices.instance.getToken();
          final downloadDio = Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 25),
              receiveTimeout: const Duration(seconds: 25),
              headers: token.isNotEmpty
                  ? {'Authorization': 'Bearer $token'}
                  : {},
            ),
          );
          final response = await downloadDio.get<List<int>>(
            fileUrl,
            options: Options(responseType: ResponseType.bytes),
          );
          if (response.data != null && response.data!.isNotEmpty) {
            downloadedBytes = Uint8List.fromList(response.data!);
          }
        } catch (e) {
          debugPrint("Authenticated download failed: $e. Trying non-auth...");
          try {
            final plainDio = Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );
            final response = await plainDio.get<List<int>>(
              fileUrl,
              options: Options(responseType: ResponseType.bytes),
            );
            if (response.data != null && response.data!.isNotEmpty) {
              downloadedBytes = Uint8List.fromList(response.data!);
            }
          } catch (e2) {
            debugPrint("Non-auth plain download failed: $e2");
          }
        }
      }

      Uint8List? pdfBytesToShare;
      String finalFileName = '';

      if (downloadedBytes != null && downloadedBytes.isNotEmpty) {
        final isPdf = rawFileName.toLowerCase().endsWith('.pdf') ||
            (hasPhotoPath && photoPath.toLowerCase().endsWith('.pdf'));

        if (isPdf) {
          pdfBytesToShare = downloadedBytes;
          finalFileName = rawFileName.toLowerCase().endsWith('.pdf')
              ? rawFileName
              : '$rawFileName.pdf';
        } else {
          // Wrap image inside an official A4 PDF document
          try {
            final doc = pw.Document();
            final image = pw.MemoryImage(downloadedBytes);
            doc.addPage(
              pw.Page(
                pageFormat: PdfPageFormat.a4,
                margin: const pw.EdgeInsets.all(32),
                build: (pw.Context context) {
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'TENANT NATIONAL ID DOCUMENT',
                                style: pw.TextStyle(
                                  fontSize: 18,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.blue900,
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                'Official Tenant Identity Record · IMUSA Property',
                                style: const pw.TextStyle(
                                  fontSize: 10,
                                  color: PdfColors.grey700,
                                ),
                              ),
                            ],
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: pw.BoxDecoration(
                              color: PdfColors.green50,
                              borderRadius: pw.BorderRadius.circular(6),
                              border: pw.Border.all(color: PdfColors.green300),
                            ),
                            child: pw.Text(
                              'VERIFIED',
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.green800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 12),
                      pw.Divider(thickness: 1, color: PdfColors.grey300),
                      pw.SizedBox(height: 10),
                      pw.Table(
                        children: [
                          pw.TableRow(
                            children: [
                              _pdfField('Tenant Name', tenant.fullName),
                              _pdfField('Document / NID No', tenant.nid),
                            ],
                          ),
                          pw.TableRow(
                            children: [
                              _pdfField('Property', tenant.propertyName),
                              _pdfField('Flat / Unit', tenant.unitLabel),
                            ],
                          ),
                          pw.TableRow(
                            children: [
                              _pdfField(
                                  'Email',
                                  tenant.email.isNotEmpty
                                      ? tenant.email
                                      : 'N/A'),
                              _pdfField(
                                  'Phone',
                                  tenant.phone.isNotEmpty
                                      ? tenant.phone
                                      : 'N/A'),
                            ],
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 14),
                      pw.Divider(thickness: 1, color: PdfColors.grey300),
                      pw.SizedBox(height: 12),
                      pw.Expanded(
                        child: pw.Center(
                          child: pw.Image(image, fit: pw.BoxFit.contain),
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        'Attached NID Proof Document · Generated on ${DateTime.now().toLocal().toString().split('.').first}',
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
            pdfBytesToShare = await doc.save();
            finalFileName =
                '${tenant.fullName.replaceAll(' ', '_')}_NID.pdf';
          } catch (e) {
            debugPrint("Failed to embed image in PDF: $e");
          }
        }
      }

      // If no image on server or image couldn't be decoded, generate official NID Verification PDF
      if (pdfBytesToShare == null) {
        final doc = pw.Document();
        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(36),
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'TENANT IDENTITY & NID RECORD',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue900,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Official Tenant Verification Certificate',
                            style: const pw.TextStyle(
                              fontSize: 11,
                              color: PdfColors.grey700,
                            ),
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.blue50,
                          borderRadius: pw.BorderRadius.circular(6),
                          border: pw.Border.all(color: PdfColors.blue300),
                        ),
                        child: pw.Text(
                          tenant.isActive ? 'ACTIVE' : 'INACTIVE',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 14),
                  pw.Divider(thickness: 1.2, color: PdfColors.grey400),
                  pw.SizedBox(height: 14),
                  pw.Text(
                    'Tenant Information',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table(
                    children: [
                      pw.TableRow(
                        children: [
                          _pdfField('Full Name', tenant.fullName),
                          _pdfField('National ID / Doc No', tenant.nid),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          _pdfField(
                              'Date of Birth',
                              tenant.dateOfBirth.isNotEmpty
                                  ? tenant.dateOfBirth
                                  : 'N/A'),
                          _pdfField('Document Status',
                              hasPhotoPath ? 'Uploaded On File' : 'Pending Upload'),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          _pdfField(
                              'Email Address',
                              tenant.email.isNotEmpty
                                  ? tenant.email
                                  : 'N/A'),
                          _pdfField(
                              'Contact Phone',
                              tenant.phone.isNotEmpty
                                  ? tenant.phone
                                  : 'N/A'),
                        ],
                      ),
                      if (tenant.emergencyContact.isNotEmpty ||
                          tenant.address.isNotEmpty)
                        pw.TableRow(
                          children: [
                            _pdfField(
                                'Emergency Contact',
                                tenant.emergencyContact.isNotEmpty
                                    ? tenant.emergencyContact
                                    : 'N/A'),
                            _pdfField(
                                'Address',
                                tenant.address.isNotEmpty
                                    ? tenant.address
                                    : 'N/A'),
                          ],
                        ),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Divider(thickness: 1, color: PdfColors.grey300),
                  pw.SizedBox(height: 14),
                  pw.Text(
                    'Tenancy & Record Details',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table(
                    children: [
                      pw.TableRow(
                        children: [
                          _pdfField('Property', tenant.propertyName),
                          _pdfField('Unit / Flat', tenant.unitLabel),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          _pdfField('Monthly Rent',
                              '£${tenant.deposit.monthlyRent.toStringAsFixed(0)}'),
                          _pdfField('Deposit Held',
                              '£${tenant.deposit.depositAmount.toStringAsFixed(0)} (${tenant.deposit.scheme})'),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          _pdfField(
                              'Move-in Date', tenant.deposit.moveInDate),
                          _pdfField('Lease End Date',
                              tenant.deposit.leaseEndsDate),
                        ],
                      ),
                    ],
                  ),
                  pw.Spacer(),
                  pw.Divider(thickness: 0.8, color: PdfColors.grey400),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Issued by IMUSA Property Management Platform',
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.grey600),
                      ),
                      pw.Text(
                        'Generated: ${DateTime.now().toLocal().toString().split('.').first}',
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.grey600),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );

        pdfBytesToShare = await doc.save();
        finalFileName =
            'Tenant_NID_Verification_${tenant.fullName.replaceAll(' ', '_')}.pdf';
      }

      // Try local save for persistence
      try {
        final dir = await getApplicationDocumentsDirectory();
        final localFile = File('${dir.path}/$finalFileName');
        await localFile.writeAsBytes(pdfBytesToShare);
      } catch (e) {
        debugPrint("Error writing local file: $e");
      }

      // Direct native PDF layout & download / print preview
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytesToShare!,
        name: finalFileName,
      );

      AppSnackBar.success("NID document ready: $finalFileName");
    } catch (e) {
      errorLog("downloadNidDocument", e);
      AppSnackBar.error("Failed to download NID document: $e");
    } finally {
      isDownloadingNid.value = false;
    }
  }

  static pw.Widget _pdfField(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  void openLeaseAgreement() => Get.toNamed(AppRoutes.leaseAgreementScreen);

  void openNidDocument() => Get.toNamed(AppRoutes.nidDocumentScreen);

  void openDeposit() => Get.toNamed(AppRoutes.tenantDepositScreen);

  void openPaymentsHistory() => Get.toNamed(AppRoutes.tenantPaymentsHistoryScreen);

  Future<void> openKeys() async {
    await fetchTenantKeys();
    Get.toNamed(AppRoutes.tenantKeysScreen);
  }

  Future<void> fetchTenantKeys() async {
    final tenant = selectedTenant.value;
    final flatId = tenant?.flatId;
    if (tenant == null || flatId == null || flatId.isEmpty) {
      return;
    }

    isLoadingTenantKeys.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.flatKeys(flatId),
      );
      if (response == null || response['success'] != true) return;

      final list = response['data'] as List<dynamic>? ?? [];
      final keys = list.whereType<Map<String, dynamic>>().map((json) {
        return KeySetModel(
          id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
          keyType: json['keyType']?.toString() ?? '',
          quantity: (json['quantity'] as num?)?.toInt() ?? 1,
          location: json['location']?.toString() ?? '',
          heldBy: json['heldBy']?.toString() ?? '',
        );
      }).toList();

      selectedTenant.value = tenant.copyWith(
        keySets: keys,
        keysSummary: keys.isEmpty
            ? 'No keys assigned'
            : '${keys.length} key set${keys.length == 1 ? '' : 's'} assigned',
      );
    } catch (e) {
      errorLog('fetchTenantKeys', e);
    } finally {
      isLoadingTenantKeys.value = false;
    }
  }

  void openEditKeys({KeySetModel? key}) {
    tenantKeysFormMode.value = 'edit';
    editingSingleKey.value = key;
    if (key != null) {
      editingKeySets.value = [
        KeySetModel(
          id: key.id,
          keyType: key.keyType,
          quantity: key.quantity,
          location: key.location,
          heldBy: key.heldBy,
        ),
      ];
    } else {
      editingKeySets.value = selectedTenant.value?.keySets
              .map(
                (k) => KeySetModel(
                  id: k.id,
                  keyType: k.keyType,
                  quantity: k.quantity,
                  location: k.location,
                  heldBy: k.heldBy,
                ),
              )
              .toList() ??
          [];
    }
    Get.toNamed(AppRoutes.tenantEditKeysScreen);
  }

  void openAddTenantKey() {
    tenantKeysFormMode.value = 'add';
    editingSingleKey.value = null;
    editingKeySets.value = [
      KeySetModel(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        keyType: '',
        quantity: 1,
        location: '',
        heldBy: '',
      ),
    ];
    Get.toNamed(AppRoutes.tenantEditKeysScreen);
  }

  void updateEditingKeyField(
    String id, {
    String? keyType,
    int? quantity,
    String? location,
    String? heldBy,
  }) {
    final index = editingKeySets.indexWhere((k) => k.id == id);
    if (index == -1) return;
    final k = editingKeySets[index];
    editingKeySets[index] = KeySetModel(
      id: k.id,
      keyType: keyType ?? k.keyType,
      quantity: quantity ?? k.quantity,
      location: location ?? k.location,
      heldBy: heldBy ?? k.heldBy,
    );
  }

  Future<void> removeEditingKeySet(String id) async {
    if (_isPersistedKeyId(id)) {
      final deleted = await deleteTenantKey(id, popOnSuccess: false);
      if (!deleted) return;
    }
    editingKeySets.removeWhere((k) => k.id == id);
  }

  void addEditingKeySet() {
    editingKeySets.add(
      KeySetModel(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        keyType: '',
        quantity: 1,
        location: '',
        heldBy: '',
      ),
    );
  }

  bool _isPersistedKeyId(String id) =>
      id.isNotEmpty && !id.startsWith('new_') && id.length > 8;

  Future<void> saveKeys() async {
    final tenant = selectedTenant.value;
    final flatId = tenant?.flatId;
    if (tenant == null || flatId == null || flatId.isEmpty) {
      AppSnackBar.error('Flat not found for this tenant');
      return;
    }
    if (editingKeySets.isEmpty) {
      AppSnackBar.error('Please add at least one key set');
      return;
    }
    for (final k in editingKeySets) {
      if (k.keyType.trim().isEmpty) {
        AppSnackBar.error('Please enter key type');
        return;
      }
    }
    if (isSavingTenantKeys.value) return;
    isSavingTenantKeys.value = true;

    try {
      for (final k in editingKeySets) {
        final body = {
          'keyType': k.keyType.trim(),
          'quantity': k.quantity,
          'location': k.location.trim(),
          'heldBy': k.heldBy.trim(),
        };
        final isEdit = _isPersistedKeyId(k.id);
        final response = isEdit
            ? await ApiServices.instance.patchServices(
                url: AppApiUrl.instance.flatKey(flatId, k.id),
                body: body,
              )
            : await ApiServices.instance.postServices(
                url: AppApiUrl.instance.flatKeys(flatId),
                body: body,
              );

        if (response == null ||
            !(response['success'] == true ||
                response['statusCode'] == 200 ||
                response['statusCode'] == 201)) {
          AppSnackBar.error(
            response?['message']?.toString() ?? 'Failed to save key',
          );
          return;
        }
      }

      await fetchTenantKeys();
      Get.back();
      AppSnackBar.success('Keys updated successfully');
    } catch (e) {
      errorLog('saveKeys', e);
      AppSnackBar.error('Failed to save keys');
    } finally {
      isSavingTenantKeys.value = false;
    }
  }

  void confirmDeleteTenantKey(KeySetModel key) {
    ConfirmActionDialog.show(
      title: 'Delete Key',
      message: 'Are you sure you want to delete "${key.keyType}"?',
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteTenantKey(key.id),
    );
  }

  Future<bool> deleteTenantKey(String id, {bool popOnSuccess = true}) async {
    final tenant = selectedTenant.value;
    final flatId = tenant?.flatId;
    if (tenant == null || flatId == null || flatId.isEmpty) {
      AppSnackBar.error('Flat not found for this tenant');
      return false;
    }

    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.flatKey(flatId, id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        await fetchTenantKeys();
        if (popOnSuccess) {
          AppSnackBar.success(
            response['message']?.toString() ?? 'Key deleted successfully',
          );
        }
        return true;
      }
      if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
      return false;
    } catch (e) {
      errorLog('deleteTenantKey', e);
      AppSnackBar.error('Failed to delete key');
      return false;
    }
  }

  Future<void> openNotes() async {
    await fetchTenantNotes();
    Get.toNamed(AppRoutes.tenantNotesScreen);
  }

  String _formatNoteDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    return PropertiesController.formatDate(dt.toLocal());
  }

  Future<void> fetchTenantNotes() async {
    final tenant = selectedTenant.value;
    if (tenant == null || tenant.id.isEmpty) return;

    isLoadingTenantNotes.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantNotes(tenant.id),
      );
      if (response == null || response['success'] != true) return;

      final list = response['data'] as List<dynamic>? ?? [];
      final notes = list.whereType<Map<String, dynamic>>().map((json) {
        final text = json['notes']?.toString() ??
            json['text']?.toString() ??
            json['note']?.toString() ??
            '';
        return TenantNoteModel(
          id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
          text: text,
          dateLabel: _formatNoteDate(
            json['updatedAt']?.toString() ?? json['createdAt']?.toString(),
          ),
          authorLabel: json['author']?.toString() ?? 'Landlord',
        );
      }).toList();

      tenantNotesRx.value = notes;
      selectedTenant.value = tenant.copyWith(
        notes: notes,
        latestNoteSummary: notes.isNotEmpty ? notes.first.text : '',
        latestNoteDateLabel: notes.isNotEmpty ? notes.first.dateLabel : '',
      );
    } catch (e) {
      errorLog('fetchTenantNotes', e);
    } finally {
      isLoadingTenantNotes.value = false;
    }
  }

  void openAddNote() {
    tenantNotesFormMode.value = 'add';
    editingTenantNote.value = null;
    noteTextController.clear();
    Get.toNamed(AppRoutes.tenantAddNoteScreen);
  }

  void openEditNote(TenantNoteModel note) {
    tenantNotesFormMode.value = 'edit';
    editingTenantNote.value = note;
    noteTextController.text = note.text;
    Get.toNamed(AppRoutes.tenantAddNoteScreen);
  }

  void openEditNotesFromAppBar() {
    if (tenantNotesRx.isEmpty) {
      AppSnackBar.error('No notes available to edit');
      return;
    }
    openEditNote(tenantNotesRx.first);
  }

  Future<void> saveNote() async {
    final tenant = selectedTenant.value;
    if (tenant == null || tenant.id.isEmpty) {
      AppSnackBar.error('Tenant not found');
      return;
    }
    final text = noteTextController.text.trim();
    if (text.isEmpty) {
      AppSnackBar.error('Please enter a note');
      return;
    }
    if (isSavingTenantNote.value) return;
    isSavingTenantNote.value = true;

    final isEdit = tenantNotesFormMode.value == 'edit' &&
        editingTenantNote.value != null;
    final body = {'notes': text};

    try {
      final response = isEdit
          ? await ApiServices.instance.patchServices(
              url: AppApiUrl.instance.tenantNote(
                tenant.id,
                editingTenantNote.value!.id,
              ),
              body: body,
            )
          : await ApiServices.instance.postServices(
              url: AppApiUrl.instance.tenantNotes(tenant.id),
              body: body,
            );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            (isEdit ? 'Note updated successfully' : 'Note saved successfully');
        await fetchTenantNotes();
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('saveNote', e);
      AppSnackBar.error(isEdit ? 'Failed to update note' : 'Failed to save note');
    } finally {
      isSavingTenantNote.value = false;
    }
  }

  void confirmDeleteNote(String id) {
    ConfirmActionDialog.show(
      title: ConstString.deleteNote,
      message: ConstString.removeThisNote,
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteTenantNote(id),
    );
  }

  Future<void> deleteTenantNote(String id) async {
    final tenant = selectedTenant.value;
    if (tenant == null || tenant.id.isEmpty) {
      AppSnackBar.error('Tenant not found');
      return;
    }
    try {
      final response = await ApiServices.instance.deleteServices(
        url: AppApiUrl.instance.tenantNote(tenant.id, id),
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        await fetchTenantNotes();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Note deleted successfully',
        );
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog('deleteTenantNote', e);
      AppSnackBar.error('Failed to delete note');
    }
  }

  void openDocuments() {
    tenantDocumentsRx.value = List.of(selectedTenant.value?.documents ?? []);
    Get.toNamed(AppRoutes.landlordTenantDocumentsScreen);
  }

  void showUploadDocumentPicker() {
    Get.bottomSheet(
      const UploadDocumentBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> pickAndUploadTenantDocument(UploadDocCategory category) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final file = result?.files.firstOrNull;
    if (file == null) return;
    // TODO: Replace with Dio API upload call once backend endpoint is ready.
    tenantDocumentsRx.insert(0, TenantDocumentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fileName: file.name,
      dateLabel: 'Just now',
      categoryLabel: category.label,
    ));
    AppSnackBar.success('Document uploaded');
  }

  final RxString inviteEmail = ''.obs;
  final RxString inviteRent = ''.obs;

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  String _formatDateApi(DateTime? date) {
    if (date == null) return '';
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void openInviteTenant({
    UnitModel? preselectedUnit,
    double? preselectedRent,
  }) {
    inviteUnit.value = preselectedUnit;
    inviteFlatLocked.value = preselectedUnit != null;
    inviteEmail.value = '';
    inviteRent.value = '';
    isCustomPassword.value = false;
    invitePasswordController.clear();
    isPasswordVisible.value = false;
    inviteEmailController.clear();
    invitePersonalMessageController.clear();
    flatRentController.clear();
    leaseStartDate.value = null;
    leaseEndDate.value = null;
    securityDepositController.clear();
    advanceRentController.clear();
    inviteDepositScheme.value = DepositScheme.myDeposits;
    protectionReferenceController.clear();

    if (preselectedUnit != null) {
      double? rent;
      for (final f in flats) {
        if (f.id == preselectedUnit.id && f.rent > 0) {
          rent = f.rent;
          break;
        }
      }
      rent ??= (preselectedRent != null && preselectedRent > 0)
          ? preselectedRent
          : null;
      if (rent != null) {
        final rentStr = rent.toInt().toString();
        flatRentController.text = rentStr;
        inviteRent.value = rentStr;
        securityDepositController.text = rentStr;
        advanceRentController.text = rentStr;
      }
    }

    Get.toNamed(AppRoutes.inviteTenantStep1Screen);
  }

  bool get canProceedInviteStep1 {
    final email = inviteEmailController.text.trim();
    if (inviteUnit.value == null || email.isEmpty) return false;
    if (isCustomPassword.value &&
        invitePasswordController.text.trim().length < 8) {
      return false;
    }
    return true;
  }

  bool get canProceedInviteStep2 =>
      leaseStartDate.value != null &&
      leaseEndDate.value != null &&
      inviteDepositScheme.value != null;

  void goToInviteStep2() {
    inviteEmail.value = inviteEmailController.text.trim();

    if (inviteUnit.value == null) {
      AppSnackBar.error('Please select a flat');
      return;
    }
    if (inviteEmail.value.isEmpty) {
      AppSnackBar.error('Please enter tenant email');
      return;
    }
    if (!GetUtils.isEmail(inviteEmail.value)) {
      AppSnackBar.error('Please enter a valid email address');
      return;
    }
    if (isCustomPassword.value) {
      final pwd = invitePasswordController.text.trim();
      if (pwd.length < 8) {
        AppSnackBar.error('Password must be at least 8 characters');
        return;
      }
    }

    // Ensure fixed flat rent is populated from selected flat
    if (inviteRent.value.isEmpty && inviteUnit.value != null) {
      UnitDetailModel? matched;
      for (final f in flats) {
        if (f.id == inviteUnit.value!.id) {
          matched = f;
          break;
        }
      }
      if (matched != null && matched.rent > 0) {
        final rentStr = matched.rent.toInt().toString();
        flatRentController.text = rentStr;
        inviteRent.value = rentStr;
      }
    }

    // Default security deposit & advance rent to flat rent if empty
    if (securityDepositController.text.trim().isEmpty &&
        inviteRent.value.isNotEmpty) {
      securityDepositController.text = inviteRent.value;
    }
    if (advanceRentController.text.trim().isEmpty &&
        inviteRent.value.isNotEmpty) {
      advanceRentController.text = inviteRent.value;
    }

    Get.toNamed(AppRoutes.inviteTenantStep2Screen);
  }

  void goToInviteStep3() {
    if (leaseStartDate.value == null) {
      AppSnackBar.error('Please select lease start date');
      return;
    }
    if (leaseEndDate.value == null) {
      AppSnackBar.error('Please select lease end date');
      return;
    }
    if (leaseEndDate.value!.isBefore(leaseStartDate.value!)) {
      AppSnackBar.error('Lease end date must be after lease start date');
      return;
    }
    if (inviteDepositScheme.value == null) {
      AppSnackBar.error('Please select a deposit protection scheme');
      return;
    }

    if (securityDepositController.text.trim().isEmpty &&
        inviteRent.value.isNotEmpty) {
      securityDepositController.text = inviteRent.value;
    }
    if (advanceRentController.text.trim().isEmpty &&
        inviteRent.value.isNotEmpty) {
      advanceRentController.text = inviteRent.value;
    }

    Get.toNamed(AppRoutes.inviteTenantStep3Screen);
  }

  Future<void> pickLeaseDate(BuildContext context, Rx<DateTime?> target) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) target.value = picked;
  }

  Future<void> sendInvitation() async {
    final prop = property.value;
    final unit = inviteUnit.value;
    if (prop == null || prop.id.isEmpty) {
      AppSnackBar.error('Property details not found');
      return;
    }
    if (unit == null || unit.id.isEmpty) {
      AppSnackBar.error('Please select a flat');
      return;
    }

    final email = inviteEmailController.text.trim();
    if (email.isEmpty) {
      AppSnackBar.error('Please enter tenant email');
      return;
    }

    if (leaseStartDate.value == null) {
      AppSnackBar.error('Please select lease start date');
      return;
    }
    if (leaseEndDate.value == null) {
      AppSnackBar.error('Please select lease end date');
      return;
    }

    final String password = isCustomPassword.value
        ? invitePasswordController.text.trim()
        : '12345678';

    if (isCustomPassword.value && password.length < 8) {
      AppSnackBar.error('Password must be at least 8 characters');
      return;
    }

    int rent =
        int.tryParse(inviteRent.value.replaceAll(RegExp(r'\D'), '')) ?? 0;
    if (rent <= 0) {
      for (final f in flats) {
        if (f.id == unit.id && f.rent > 0) {
          rent = f.rent.toInt();
          break;
        }
      }
    }

    final secDeposit = int.tryParse(
            securityDepositController.text.replaceAll(RegExp(r'\D'), '')) ??
        rent;

    final advRent = int.tryParse(
            advanceRentController.text.replaceAll(RegExp(r'\D'), '')) ??
        rent;

    final scheme = inviteDepositScheme.value?.apiKey ?? 'my_deposits';

    final String message =
        invitePersonalMessageController.text.trim().isNotEmpty
            ? invitePersonalMessageController.text.trim()
            : 'Welcome to ${unit.label}! Please review your lease terms.';

    final Map<String, dynamic> payload = {
      "property": prop.id,
      "flat": unit.id,
      "email": email,
      "password": password,
      "rentAmount": rent,
      "leaseStartDate": _formatDateApi(leaseStartDate.value!),
      "leaseEndDate": _formatDateApi(leaseEndDate.value!),
      "securityDeposit": secDeposit,
      "advanceRent": advRent,
      "depositProtectionScheme": scheme,
      "personalMessage": message,
    };

    if (isSendingInvite.value) return;
    isSendingInvite.value = true;

    try {
      final url = AppApiUrl.instance.inviteTenant;
      final response = await ApiServices.instance.postServices(
        url: url,
        body: payload,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final successMsg = response['message']?.toString() ??
            'Invitation sent successfully to $email';
        AppSnackBar.success(successMsg);

        // Fetch refreshed property details to update flats and tenants
        fetchPropertyDetails(prop.id);
        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }

        // Return to property detail screen
        Get.until(
            (route) => route.settings.name == AppRoutes.propertyDetailScreen);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("sendInvitation", e);
      AppSnackBar.error("Failed to send invitation: $e");
    } finally {
      isSendingInvite.value = false;
    }
  }

  Future<void> fetchServices() async {
    updateServicesForSelectedFlat();
  }

  List<String> _extractPhotos(dynamic map, String primaryKey, String defaultAsset) {
    final List<String> result = [];
    if (map is Map<String, dynamic>) {
      final arrayCandidates = [
        '${primaryKey}s',
        'photos',
        'images',
        'meterPhotos',
        'routerPhotos',
        'councilPhotos',
        'parkingPhotos',
      ];
      for (final key in arrayCandidates) {
        final val = map[key];
        if (val is List) {
          for (final item in val) {
            final s = item?.toString().trim();
            if (s != null && s.isNotEmpty && !result.contains(s)) {
              result.add(s);
            }
          }
        }
      }

      final singleCandidates = [
        primaryKey,
        'photo',
        'image',
      ];
      for (final key in singleCandidates) {
        final val = map[key];
        if (val is String && val.trim().isNotEmpty) {
          final s = val.trim();
          if (!result.contains(s)) {
            result.add(s);
          }
        } else if (val is List) {
          for (final item in val) {
            final s = item?.toString().trim();
            if (s != null && s.isNotEmpty && !result.contains(s)) {
              result.add(s);
            }
          }
        }
      }
    }

    if (result.isEmpty && defaultAsset.isNotEmpty) {
      result.add(defaultAsset);
    }
    return result;
  }

  void updateServicesForSelectedFlat() {
    final List<ServiceModel> list = [];
    final propData = property.value?.rawData ?? {};

    // ── Flat-specific utilities: Gas, Electricity, Water, Wi-Fi ──
    // ONLY show if a flat is selected!
    if (selectedServicesFlat.value != null) {
      final utilData =
          flatUtilitiesData.value ?? selectedServicesFlat.value?.rawData ?? {};

      // 1. Gas
      final gas = utilData['gas'] is Map<String, dynamic>
          ? utilData['gas'] as Map<String, dynamic>
          : null;
      final gasSupplier = gas?['supplier']?.toString() ?? '';
      final gasMprn = gas?['mprn']?.toString() ?? '';
      final gasLocation = gas?['location']?.toString() ?? '';
      final gasShutOff = gas?['shutOff']?.toString() ?? '';
      final gasHelpline = gas?['helpline']?.toString() ?? '';
      final gasNotes = gas?['notes']?.toString() ?? '';
      final gasPhotos = _extractPhotos(gas, 'meterPhoto', '');
      final gasSummary = [
        if (gasSupplier.isNotEmpty) gasSupplier,
        if (gasMprn.isNotEmpty) 'MPRN $gasMprn',
      ].join(' · ');

      list.add(
        ServiceModel(
          type: ServiceType.gas,
          photos: gasPhotos,
          summaryLine: gasSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: gasSupplier),
            ServiceFieldModel(key: 'mprn', label: 'MPRN', value: gasMprn),
            ServiceFieldModel(
                key: 'location', label: 'Location', value: gasLocation),
            ServiceFieldModel(
                key: 'shutOff', label: 'Shut-off', value: gasShutOff),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: gasHelpline),
            ServiceFieldModel(
                key: 'notes',
                label: 'Notes',
                value: gasNotes,
                isMultiline: true),
          ],
        ),
      );

      // 2. Electricity
      final elec = utilData['electricity'] is Map<String, dynamic>
          ? utilData['electricity'] as Map<String, dynamic>
          : null;
      final elecSupplier = elec?['supplier']?.toString() ?? '';
      final elecMpan = elec?['mprn']?.toString() ?? '';
      final elecLocation = elec?['location']?.toString() ?? '';
      final elecConsumer = elec?['consumerUnit']?.toString() ?? '';
      final elecHelpline = elec?['helpline']?.toString() ?? '';
      final elecNotes = elec?['notes']?.toString() ?? '';
      final elecPhotos = _extractPhotos(elec, 'meterPhoto', '');
      final elecSummary = [
        if (elecSupplier.isNotEmpty) elecSupplier,
        if (elecMpan.isNotEmpty) 'MPAN: $elecMpan',
      ].join(' · ');

      list.add(
        ServiceModel(
          type: ServiceType.electricity,
          photos: elecPhotos,
          summaryLine: elecSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: elecSupplier),
            ServiceFieldModel(key: 'mprn', label: 'MPRN', value: elecMpan),
            ServiceFieldModel(
                key: 'location', label: 'Location', value: elecLocation),
            ServiceFieldModel(
                key: 'consumerUnit',
                label: 'Consumer unit',
                value: elecConsumer),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: elecHelpline),
            ServiceFieldModel(
                key: 'notes',
                label: 'Notes',
                value: elecNotes,
                isMultiline: true),
          ],
        ),
      );

      // 3. Water
      final water = utilData['water'] is Map<String, dynamic>
          ? utilData['water'] as Map<String, dynamic>
          : null;
      final waterSupplier = water?['supplier']?.toString() ?? '';
      final waterMeter = water?['meterNumber']?.toString() ?? '';
      final waterStopcock = water?['stopcock']?.toString() ?? '';
      final waterValve = water?['streetValve']?.toString() ?? '';
      final waterHelpline = water?['helpline']?.toString() ?? '';
      final waterNotes = water?['notes']?.toString() ?? '';
      final waterPhotos = _extractPhotos(water, 'meterPhoto', '');
      final waterSummary = [
        if (waterSupplier.isNotEmpty) waterSupplier,
        if (waterMeter.isNotEmpty) 'Meter $waterMeter',
      ].join(' · ');

      list.add(
        ServiceModel(
          type: ServiceType.water,
          photos: waterPhotos,
          summaryLine: waterSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: waterSupplier),
            ServiceFieldModel(
                key: 'meterNumber', label: 'Meter number', value: waterMeter),
            ServiceFieldModel(
                key: 'stopcock', label: 'Stopcock', value: waterStopcock),
            ServiceFieldModel(
                key: 'streetValve',
                label: 'Street valve',
                value: waterValve),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: waterHelpline),
            ServiceFieldModel(
                key: 'notes',
                label: 'Notes',
                value: waterNotes,
                isMultiline: true),
          ],
        ),
      );

      // 4. Wi-Fi
      final wifi = utilData['wifi'] is Map<String, dynamic>
          ? utilData['wifi'] as Map<String, dynamic>
          : null;
      final wifiProvider = wifi?['provider']?.toString() ?? '';
      final wifiNetwork = wifi?['network']?.toString() ?? '';
      final wifiPassword = wifi?['password']?.toString() ?? '';
      final wifiRouter = wifi?['router']?.toString() ?? '';
      final wifiHelpline = wifi?['supportNumber']?.toString() ?? '';
      final wifiNotes = wifi?['notes']?.toString() ?? '';
      final wifiPhotos = _extractPhotos(wifi, 'routerPhoto', '');
      final wifiSummary = [
        if (wifiProvider.isNotEmpty) wifiProvider,
        if (wifiNotes.isNotEmpty) wifiNotes,
      ].join(' · ');

      list.add(
        ServiceModel(
          type: ServiceType.wifi,
          photos: wifiPhotos,
          summaryLine: wifiSummary,
          fields: [
            ServiceFieldModel(
                key: 'provider', label: 'Provider', value: wifiProvider),
            ServiceFieldModel(
                key: 'network', label: 'Network', value: wifiNetwork),
            ServiceFieldModel(
                key: 'password', label: 'Password', value: wifiPassword),
            ServiceFieldModel(
                key: 'router', label: 'Router', value: wifiRouter),
            ServiceFieldModel(
                key: 'supportNumber',
                label: 'Support number',
                value: wifiHelpline),
            ServiceFieldModel(
                key: 'notes',
                label: 'Notes',
                value: wifiNotes,
                isMultiline: true),
          ],
        ),
      );
    }

    // ── Communal Services: Council & Parking (ALWAYS shown from Property) ──
    final council = propData['council'] is Map<String, dynamic>
        ? propData['council'] as Map<String, dynamic>
        : null;
    final councilAuthority = council?['authority']?.toString() ?? '';
    String councilTaxBand = council?['taxBand']?.toString() ??
        property.value?.councilTaxBand?.label ??
        '';
    if (councilTaxBand.isNotEmpty) {
      if (councilTaxBand.toLowerCase().startsWith('band_')) {
        councilTaxBand =
            'Band ${councilTaxBand.substring(5).toUpperCase()}';
      } else if (!councilTaxBand.toLowerCase().contains('band')) {
        councilTaxBand = 'Band ${councilTaxBand.toUpperCase()}';
      }
    }
    final councilRef = council?['reference']?.toString() ?? '';
    final councilContact = council?['contact']?.toString() ?? '';
    final councilBins = council?['bins']?.toString() ?? '';
    final councilPhotos = _extractPhotos(council, 'councilPhoto', '');
    final councilSummary = [
      if (councilTaxBand.isNotEmpty) councilTaxBand,
      if (councilAuthority.isNotEmpty) councilAuthority,
    ].join(' · ');

    list.add(
      ServiceModel(
        type: ServiceType.council,
        photos: councilPhotos,
        summaryLine: councilSummary,
        fields: [
          ServiceFieldModel(
              key: 'authority', label: 'Authority', value: councilAuthority),
          ServiceFieldModel(
              key: 'taxBand',
              label: 'Tax band',
              value: councilTaxBand,
              dropdownOptions: [
                'Band A',
                'Band B',
                'Band C',
                'Band D',
                'Band E',
                'Band F',
                'Band G',
                'Band H',
                'Not applicable'
              ]),
          ServiceFieldModel(
              key: 'reference', label: 'Reference', value: councilRef),
          ServiceFieldModel(
              key: 'contact', label: 'Contact', value: councilContact),
          ServiceFieldModel(key: 'bins', label: 'Bins', value: councilBins),
        ],
      ),
    );

    final parking = propData['parking'] is Map<String, dynamic>
        ? propData['parking'] as Map<String, dynamic>
        : null;
    final parkingType = parking?['parkingType']?.toString() ?? '';
    final parkingAllocated = parking?['allocatedCount']?.toString() ?? '';
    final parkingSpace = parking?['space']?.toString() ?? '';
    final parkingPermit = parking?['permit']?.toString() ?? '';
    final parkingNotes = parking?['notes']?.toString() ?? '';
    final parkingPhotos = _extractPhotos(parking, 'parkingPhoto', '');
    final parkingSummary = [
      if (parkingType.isNotEmpty) parkingType,
      if (parkingAllocated.isNotEmpty) '$parkingAllocated Allocated Bay(s)',
    ].join(' · ');

    list.add(
      ServiceModel(
        type: ServiceType.parking,
        photos: parkingPhotos,
        summaryLine: parkingSummary,
        fields: [
          ServiceFieldModel(
              key: 'parkingType', label: 'Parking type', value: parkingType),
          ServiceFieldModel(
              key: 'space', label: 'Space / Bays', value: parkingSpace),
          ServiceFieldModel(
              key: 'permit', label: 'Permit', value: parkingPermit),
          ServiceFieldModel(
              key: 'allocatedCount',
              label: 'Allocated count',
              value: parkingAllocated),
          ServiceFieldModel(
              key: 'notes',
              label: 'Notes',
              value: parkingNotes,
              isMultiline: true),
        ],
      ),
    );

    services.value = list;
  }

  Future<void> fetchFlatUtilities(String flatId) async {
    if (flatId.isEmpty) return;
    isLoadingUtilities.value = true;
    try {
      final url = "${AppApiUrl.instance.flats}/$flatId/utilities";
      final response = await ApiServices.instance.getServices(url);
      if (response != null &&
          (response['success'] == true || response['statusCode'] == 200)) {
        final data = response['data'] as Map<String, dynamic>?;
        flatUtilitiesData.value = data;
      } else {
        flatUtilitiesData.value = null;
      }
    } catch (e) {
      errorLog("fetchFlatUtilities", e);
      flatUtilitiesData.value = null;
    } finally {
      isLoadingUtilities.value = false;
      updateServicesForSelectedFlat();
    }
  }

  void selectServicesFlat(UnitDetailModel flat) {
    selectedServicesFlat.value = flat;
    fetchFlatUtilities(flat.id);
  }

  void openPropertyPhotos() => Get.toNamed(AppRoutes.propertyPhotosScreen);

  void openFloorPlans() => Get.toNamed(AppRoutes.floorPlansScreen);

  void openServicesMeters() {
    selectedServicesFlat.value = null;
    flatUtilitiesData.value = null;
    updateServicesForSelectedFlat();
    Get.toNamed(AppRoutes.servicesMetersScreen);
  }

  void openServiceDetail(ServiceModel service) {
    selectedService.value = service;
    Get.toNamed(AppRoutes.serviceDetailScreen);
  }

  void openServiceEdit() {
    final service = selectedService.value;
    if (service == null) return;
    editingFields.value = service.fields.map((f) => f.copy()).toList();
    if (service.type == ServiceType.council) {
      _startBinEditing();
    }
    editingPhotoPaths.value = service.photos
        .where((p) => !p.startsWith('assets/'))
        .toList();
    editingPhotoPath.value = editingPhotoPaths.isNotEmpty ? editingPhotoPaths.first : null;
    Get.toNamed(AppRoutes.serviceEditScreen);
  }

  /// Open Bins schedule screen from the Records tab.
  void openBinsFromRecords() {
    _startBinEditing();
    Get.toNamed(AppRoutes.binsScheduleScreen);
  }

  /// Save Bins from the Records -> Bins screen using the existing Council endpoint.
  Future<void> saveBinsFromRecords() async {
    final councilService = services.firstWhereOrNull((s) => s.type == ServiceType.council);
    if (councilService == null) {
      AppSnackBar.error('Council details not loaded yet');
      return;
    }
    selectedService.value = councilService;
    editingFields.value = councilService.fields.map((f) => f.copy()).toList();
    editingPhotoPaths.value = councilService.photos
        .where((p) => !p.startsWith('assets/'))
        .toList();
    editingPhotoPath.value = editingPhotoPaths.isNotEmpty ? editingPhotoPaths.first : null;
    await saveServiceEdit();
  }

  /// Single-image picker for Electricity, Water, Wi-Fi, Council, and Parking.
  Future<void> pickServicePhoto() async {
    if (selectedService.value?.type == ServiceType.gas) {
      return pickServicePhotos();
    }
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) {
          editingPhotoPath.value = file.path;
          editingPhotoPaths.value = [file.path];
        }
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) {
          editingPhotoPath.value = file.path;
          editingPhotoPaths.value = [file.path];
        }
      },
    );
  }

  /// Multi-image picker (Gas only).
  Future<void> pickServicePhotos() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) {
          editingPhotoPaths.add(file.path);
          editingPhotoPath.value = editingPhotoPaths.first;
        }
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isNotEmpty) {
          for (final f in files) {
            if (!editingPhotoPaths.contains(f.path)) {
              editingPhotoPaths.add(f.path);
            }
          }
          editingPhotoPath.value = editingPhotoPaths.first;
        }
      },
    );
  }

  void removeEditingPhoto(int index) {
    if (selectedService.value?.type != ServiceType.gas) return;
    if (index < 0 || index >= editingPhotoPaths.length) return;

    final photo = editingPhotoPaths[index];
    final isServerImage = photo.startsWith('http://') ||
        photo.startsWith('https://') ||
        photo.startsWith('/uploads') ||
        photo.startsWith('uploads/');

    if (!isServerImage) {
      editingPhotoPaths.removeAt(index);
      editingPhotoPath.value =
          editingPhotoPaths.isNotEmpty ? editingPhotoPaths.first : null;
      return;
    }

    ConfirmActionDialog.show(
      title: 'Delete Image',
      message: 'Are you sure you want to delete this image?',
      confirmLabel: ConstString.delete,
      onConfirm: () => _deleteGasPhotoApi(photo),
    );
  }

  Future<void> _deleteGasPhotoApi(String photo) async {
    final flat = selectedServicesFlat.value;
    if (flat == null || flat.id.isEmpty) {
      AppSnackBar.error('Flat details not found');
      return;
    }
    if (isDeletingServicePhoto.value) return;

    String cleanUrl = photo.trim();
    if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
      final uri = Uri.tryParse(cleanUrl);
      if (uri != null && uri.path.isNotEmpty) {
        cleanUrl = uri.path;
      }
    }
    if (!cleanUrl.startsWith('/') && cleanUrl.startsWith('uploads/')) {
      cleanUrl = '/$cleanUrl';
    }

    isDeletingServicePhoto.value = true;
    try {
      final url = "${AppApiUrl.instance.flats}/${flat.id}/gas";
      final response = await ApiServices.instance.deleteServices(
        url: url,
        body: {'imageUrl': cleanUrl},
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        AppSnackBar.success(
            response['message']?.toString() ?? 'Image deleted successfully');

        // Refresh full utilities data from backend to reflect deletion everywhere
        await fetchFlatUtilities(flat.id);
        final refreshedGas =
            services.firstWhereOrNull((s) => s.type == ServiceType.gas);
        if (refreshedGas != null) {
          selectedService.value = refreshedGas;
          editingPhotoPaths.value = refreshedGas.photos
              .where((p) => !p.startsWith('assets/'))
              .toList();
          editingPhotoPath.value =
              editingPhotoPaths.isNotEmpty ? editingPhotoPaths.first : null;
        }
        final propId = property.value?.id;
        if (propId != null && propId.isNotEmpty) {
          fetchPropertyDetails(propId);
        }
      } else {
        AppSnackBar.error(
            response?['message']?.toString() ?? 'Failed to delete image');
      }
    } catch (e) {
      errorLog('_deleteGasPhotoApi', e);
      AppSnackBar.error('Failed to delete image: $e');
    } finally {
      isDeletingServicePhoto.value = false;
    }
  }

  // ── Bin collections ──────────────────────────────────────────────

  /// GET /bin-collections?propertyId=...
  Future<void> fetchBinCollections() async {
    final propId = property.value?.id ?? '';
    if (propId.isEmpty) return;
    isLoadingBins.value = true;
    try {
      final bins = await BinCollectionApi.fetch(propId);
      if (bins != null) binCollections.value = bins;
    } finally {
      isLoadingBins.value = false;
    }
  }

  /// Fill the edit form from the saved bins, then refresh from the API.
  /// If the user has not touched anything yet, the fresh data replaces it.
  void _startBinEditing() {
    editingBins.value = binCollections.map((b) => b.copy()).toList();
    _originalBins = binCollections.map((b) => b.copy()).toList();
    fetchBinCollections().then((_) {
      if (_changedBins().isEmpty) {
        editingBins.value = binCollections.map((b) => b.copy()).toList();
        _originalBins = binCollections.map((b) => b.copy()).toList();
      }
    });
  }

  List<BinScheduleModel> _changedBins() =>
      BinCollectionApi.changed(_originalBins, editingBins);

  /// True when any Council field (other than bins) or the photo changed.
  bool _councilDetailsChanged(ServiceModel current) {
    for (final f in editingFields) {
      if (f.key == 'bins') continue;
      final orig = current.fields.firstWhereOrNull((x) => x.key == f.key);
      if ((orig?.value ?? '').trim() != f.value.trim()) return true;
    }
    final origPhotos =
        current.photos.where((p) => !p.startsWith('assets/')).toList();
    if (origPhotos.length != editingPhotoPaths.length) return true;
    for (var i = 0; i < origPhotos.length; i++) {
      if (origPhotos[i] != editingPhotoPaths[i]) return true;
    }
    return false;
  }

  Future<String?> _saveBinCollections(
    String propertyId,
    List<BinScheduleModel> bins,
  ) =>
      BinCollectionApi.save(propertyId, bins);

  /// Only bins changed: hit the bin API only, then update the local Council.
  Future<void> _saveBinsOnly(
    ServiceModel current,
    String propertyId,
    List<BinScheduleModel> changedBins,
  ) async {
    if (isSavingService.value) return;
    isSavingService.value = true;
    try {
      final error = await _saveBinCollections(propertyId, changedBins);
      if (error != null) {
        AppSnackBar.error(error);
        return;
      }
      binCollections.value = editingBins.map((b) => b.copy()).toList();
      _originalBins = editingBins.map((b) => b.copy()).toList();
      fetchBinCollections();
      Get.back();
      AppSnackBar.success('Bin collections updated successfully');
    } finally {
      isSavingService.value = false;
    }
  }

  Future<void> saveServiceEdit() async {
    final current = selectedService.value;
    if (current == null) return;

    // Council: decide which API(s) to hit.
    //  - only bins changed    → POST /bin-collections only
    //  - only council changed → PATCH /properties/:id/council only
    //  - both changed         → both
    List<BinScheduleModel> changedBins = const [];
    if (current.type == ServiceType.council) {
      final propId = property.value?.id ?? '';
      if (propId.isEmpty) {
        AppSnackBar.error('Property details not found');
        return;
      }
      changedBins = _changedBins();
      final partial = changedBins.firstWhereOrNull((b) => b.isPartial);
      if (partial != null) {
        AppSnackBar.error(
            'Please select both frequency and day for ${partial.type.label}');
        return;
      }
      final councilChanged = _councilDetailsChanged(current);
      if (!councilChanged && changedBins.isEmpty) {
        AppSnackBar.message('No changes to save');
        return;
      }
      if (!councilChanged) {
        await _saveBinsOnly(current, propId, changedBins);
        return;
      }
    }

    final isPropertyLevel = current.type == ServiceType.council ||
        current.type == ServiceType.parking;

    final prop = property.value;
    final flat = selectedServicesFlat.value;

    if (isPropertyLevel) {
      if (prop == null || prop.id.isEmpty) {
        AppSnackBar.error('Property details not found');
        return;
      }
    } else {
      if (flat == null || flat.id.isEmpty) {
        AppSnackBar.error('Please select a flat to edit its utilities');
        return;
      }
    }

    String url;
    String imageFieldKey;
    switch (current.type) {
      case ServiceType.gas:
        url = "${AppApiUrl.instance.flats}/${flat!.id}/gas";
        imageFieldKey = 'meterPhoto';
        break;
      case ServiceType.electricity:
        url = "${AppApiUrl.instance.flats}/${flat!.id}/electricity";
        imageFieldKey = 'meterPhoto';
        break;
      case ServiceType.water:
        url = "${AppApiUrl.instance.flats}/${flat!.id}/water";
        imageFieldKey = 'meterPhoto';
        break;
      case ServiceType.wifi:
        url = "${AppApiUrl.instance.flats}/${flat!.id}/wifi";
        imageFieldKey = 'routerPhoto';
        break;
      case ServiceType.council:
        url = "${AppApiUrl.instance.properties}/${prop!.id}/council";
        imageFieldKey = 'councilPhoto';
        break;
      case ServiceType.parking:
        url = "${AppApiUrl.instance.properties}/${prop!.id}/parking";
        imageFieldKey = 'parkingPhoto';
        break;
    }

    if (isSavingService.value) return;
    isSavingService.value = true;

    try {
      final Map<String, dynamic> bodyData = {};
      for (var f in editingFields) {
        bodyData[f.key] = f.value;
      }

      if (current.type == ServiceType.council) {
        // Bins are saved through /bin-collections, not the council API.
        bodyData.remove('bins');

        if (bodyData['taxBand'] != null) {
          final tb = bodyData['taxBand']
              .toString()
              .trim()
              .toLowerCase()
              .replaceAll(' ', '_');
          bodyData['taxBand'] = tb;
        }
        if (bodyData['contact'] != null) {
          final digits =
              bodyData['contact'].toString().replaceAll(RegExp(r'\D'), '');
          final contactNum = int.tryParse(digits);
          if (contactNum != null) {
            bodyData['contact'] = contactNum;
          }
        }
      } else if (current.type == ServiceType.parking) {
        if (bodyData['allocatedCount'] != null) {
          final count = int.tryParse(bodyData['allocatedCount']
              .toString()
              .replaceAll(RegExp(r'\D'), ''));
          if (count != null) {
            bodyData['allocatedCount'] = count;
          }
        }
      }

      final List<Map<String, String>> files = [];
      for (final pickedPhoto in editingPhotoPaths) {
        if (pickedPhoto.isNotEmpty &&
            !pickedPhoto.startsWith('http://') &&
            !pickedPhoto.startsWith('https://') &&
            !pickedPhoto.startsWith('/uploads') &&
            !pickedPhoto.startsWith('assets/')) {
          files.add({
            'name': imageFieldKey,
            'image': pickedPhoto,
          });
        }
      }

      final existingPhotos = editingPhotoPaths
          .where((p) => p.startsWith('http') || p.startsWith('/uploads'))
          .toList();
      if (existingPhotos.isNotEmpty) {
        bodyData['existingPhotos'] = existingPhotos;
        bodyData[imageFieldKey] = existingPhotos.first;
      }

      final Map<String, dynamic> body = {
        'data': jsonEncode(bodyData),
      };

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
        final message = response['message']?.toString() ??
            '${current.type.label} updated successfully';

        // 1. Immediately update selectedService & services list with the changes
        final List<String> newPhotos = [];
        if (response['data'] is Map<String, dynamic>) {
          final resData = response['data'] as Map<String, dynamic>;
          Map<String, dynamic>? targetMap;
          if (current.type == ServiceType.council &&
              resData['council'] is Map<String, dynamic>) {
            targetMap = resData['council'] as Map<String, dynamic>;
          } else if (current.type == ServiceType.parking &&
              resData['parking'] is Map<String, dynamic>) {
            targetMap = resData['parking'] as Map<String, dynamic>;
          } else {
            targetMap = resData;
          }
          final serverPhotos = _extractPhotos(targetMap, imageFieldKey, '');
          if (serverPhotos.isNotEmpty) {
            newPhotos.addAll(serverPhotos);
          }
        }

        if (newPhotos.isEmpty) {
          newPhotos.addAll(editingPhotoPaths);
        } else {
          for (final p in editingPhotoPaths) {
            if (!newPhotos.contains(p)) {
              newPhotos.add(p);
            }
          }
        }
        if (newPhotos.isEmpty && current.photos.isNotEmpty) {
          newPhotos.addAll(current.photos);
        }

        String newSummary = current.summaryLine;
        if (current.type == ServiceType.council) {
          final tb = editingFields
                  .firstWhereOrNull((f) => f.key == 'taxBand')
                  ?.value ??
              '';
          final auth = editingFields
                  .firstWhereOrNull((f) => f.key == 'authority')
                  ?.value ??
              '';
          newSummary = '$tb · $auth';
        } else if (current.type == ServiceType.parking) {
          final pt = editingFields
                  .firstWhereOrNull((f) => f.key == 'parkingType')
                  ?.value ??
              '';
          final ac = editingFields
                  .firstWhereOrNull((f) => f.key == 'allocatedCount')
                  ?.value ??
              '';
          newSummary = '$pt · $ac Allocated Bay(s)';
        }

        final updated = ServiceModel(
          type: current.type,
          photos: newPhotos,
          fields: editingFields.map((f) => f.copy()).toList(),
          summaryLine: newSummary,
        );

        final index = services.indexWhere((s) => s.type == current.type);
        if (index != -1) {
          services[index] = updated;
        }
        selectedService.value = updated;
        if (index != -1) {
          services[index] = updated;
        }
        selectedService.value = updated;

        // 1b. Council + bins both changed → also save the changed bins.
        String? binError;
        if (current.type == ServiceType.council && changedBins.isNotEmpty) {
          binError = await _saveBinCollections(prop!.id, changedBins);
          if (binError == null) {
            binCollections.value = editingBins.map((b) => b.copy()).toList();
            _originalBins = editingBins.map((b) => b.copy()).toList();
            fetchBinCollections();
          }
        }

        // 2. Go back to previous detail screen
        Get.back();

        // 3. Show success snackbar on the previous screen
        if (binError != null) {
          AppSnackBar.error('Council saved, but bins failed: $binError');
        } else {
          AppSnackBar.success(message);
        }

        // 4. Refresh data from API in background
        if (isPropertyLevel) {
          fetchPropertyDetails(prop!.id);
          if (Get.isRegistered<PropertiesController>()) {
            Get.find<PropertiesController>().fetchProperties();
          }
        } else {
          fetchFlatUtilities(flat!.id);
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("saveServiceEdit", e);
      AppSnackBar.error("Failed to update ${current.type.label}: $e");
    } finally {
      isSavingService.value = false;
    }
  }

  Future<void> addPropertyPhoto() async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) {
          await uploadPropertyPhotos([file.path]);
        }
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isNotEmpty) {
          await uploadPropertyPhotos(files.map((f) => f.path).toList());
        }
      },
    );
  }

  Future<void> uploadPropertyPhotos(List<String> paths) async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    if (isUploadingPropertyPhoto.value) return;
    isUploadingPropertyPhoto.value = true;

    try {
      final List<Map<String, String>> files = [];
      for (var path in paths) {
        if (!path.startsWith('http://') &&
            !path.startsWith('https://') &&
            !path.startsWith('/uploads')) {
          files.add({
            'name': 'propertyPhotos',
            'image': path,
          });
        }
      }

      if (files.isEmpty) {
        AppSnackBar.error('No new image selected');
        return;
      }

      final url =
          "${AppApiUrl.instance.properties}/${currentProperty.id}/photos";

      final response = await ApiServices.instance.multipartImage(
        url,
        method: "PATCH",
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            'Property photo added successfully';
        AppSnackBar.success(message);

        // Immediately update with data returned in PATCH response
        if (response['data'] != null) {
          List<String>? newPhotos;
          if (response['data'] is Map<String, dynamic>) {
            final data = response['data'] as Map<String, dynamic>;
            if (data['propertyPhotos'] is List) {
              newPhotos = (data['propertyPhotos'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['photoUrls'] is List) {
              newPhotos = (data['photoUrls'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['_id'] != null) {
              final updatedProperty = PropertyModel.fromJson(data);
              newPhotos = updatedProperty.photoUrls;
            }
          } else if (response['data'] is List) {
            newPhotos = (response['data'] as List)
                .map((e) => e.toString())
                .toList();
          }

          if (newPhotos != null) {
            propertyPhotos.value = newPhotos;
            property.value =
                currentProperty.copyWith(photoUrls: newPhotos);
            property.refresh();
          }
        }

        // Fetch refreshed property details using property id
        await fetchPropertyDetails(currentProperty.id);

        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("uploadPropertyPhotos", e);
      AppSnackBar.error("Failed to upload property photo: $e");
    } finally {
      isUploadingPropertyPhoto.value = false;
    }
  }

  void confirmDeletePropertyPhoto(String photoUrl) {
    ConfirmActionDialog.show(
      title: 'Remove Photo',
      message: 'Are you sure you want to remove this property photo?',
      confirmLabel: ConstString.delete,
      onConfirm: () => deletePropertyPhoto(photoUrl),
    );
  }

  Future<void> deletePropertyPhoto(String photoUrl) async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    if (isDeletingPropertyPhoto.value) return;
    isDeletingPropertyPhoto.value = true;

    try {
      String cleanPhotoUrl = photoUrl;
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

      final url =
          "${AppApiUrl.instance.properties}/${currentProperty.id}/photos";

      final response = await ApiServices.instance.deleteServices(
        url: url,
        body: {
          "photoUrl": cleanPhotoUrl,
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        // Remove locally immediately for real-time responsiveness
        propertyPhotos.removeWhere((item) =>
            item == photoUrl ||
            item == cleanPhotoUrl ||
            item.endsWith(cleanPhotoUrl) ||
            cleanPhotoUrl.endsWith(item));
        propertyPhotos.refresh();

        final updatedList = List<String>.from(currentProperty.photoUrls)
          ..removeWhere((item) =>
              item == photoUrl ||
              item == cleanPhotoUrl ||
              item.endsWith(cleanPhotoUrl) ||
              cleanPhotoUrl.endsWith(item));
        property.value = currentProperty.copyWith(photoUrls: updatedList);
        property.refresh();

        if (response['data'] != null) {
          List<String>? newPhotos;
          if (response['data'] is Map<String, dynamic>) {
            final data = response['data'] as Map<String, dynamic>;
            if (data['propertyPhotos'] is List) {
              newPhotos = (data['propertyPhotos'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['photoUrls'] is List) {
              newPhotos = (data['photoUrls'] as List)
                  .map((e) => e.toString())
                  .toList();
            }
          } else if (response['data'] is List) {
            newPhotos = (response['data'] as List)
                .map((e) => e.toString())
                .toList();
          }

          if (newPhotos != null) {
            propertyPhotos.value = newPhotos;
            property.value =
                currentProperty.copyWith(photoUrls: newPhotos);
            property.refresh();
          }
        }

        final message = response['message']?.toString() ??
            'Property photo removed successfully';
        AppSnackBar.success(message);

        // Fetch refreshed property details in background
        fetchPropertyDetails(currentProperty.id);
        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("deletePropertyPhoto", e);
      AppSnackBar.error("Failed to delete property photo: $e");
    } finally {
      isDeletingPropertyPhoto.value = false;
    }
  }

  void removePropertyPhoto(int index) {
    if (index >= 0 && index < propertyPhotos.length) {
      final photoUrl = propertyPhotos[index];
      confirmDeletePropertyPhoto(photoUrl);
    }
  }

  void setPhotoAsCover(int index) {
    final current = property.value;
    if (current == null) return;
    final list = List<String>.of(current.photoUrls);
    if (index >= 0 && index < list.length) {
      final photo = list.removeAt(index);
      list.insert(0, photo);
      property.value = current.copyWith(photoUrls: list);
      propertyPhotos.value = list;
      property.refresh();
      AppSnackBar.success('Cover photo updated');
    }
  }

  Future<void> addFloorPlan() async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) {
          await uploadFloorPlanPhotos([file.path]);
        }
      },
      onGallery: () async {
        final files = await ImagePicker().pickMultiImage(imageQuality: 80);
        if (files.isNotEmpty) {
          await uploadFloorPlanPhotos(files.map((f) => f.path).toList());
        }
      },
    );
  }

  Future<void> uploadFloorPlanPhotos(List<String> paths) async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    if (isUploadingFloorPlan.value) return;
    isUploadingFloorPlan.value = true;

    try {
      final List<Map<String, String>> files = [];
      for (var path in paths) {
        if (!path.startsWith('http://') &&
            !path.startsWith('https://') &&
            !path.startsWith('/uploads')) {
          files.add({
            'name': 'floorPlanPhotos',
            'image': path,
          });
        }
      }

      if (files.isEmpty) {
        AppSnackBar.error('No new image selected');
        return;
      }

      final url =
          "${AppApiUrl.instance.properties}/${currentProperty.id}/floor-plans";

      final response = await ApiServices.instance.multipartImage(
        url,
        method: "PATCH",
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message = response['message']?.toString() ??
            'Floor plan added successfully';
        AppSnackBar.success(message);

        // Immediately update with data returned in PATCH response
        if (response['data'] != null) {
          List<String>? newFloorPlans;
          if (response['data'] is Map<String, dynamic>) {
            final data = response['data'] as Map<String, dynamic>;
            if (data['floorPlanPhotos'] is List) {
              newFloorPlans = (data['floorPlanPhotos'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['floorPlanUrls'] is List) {
              newFloorPlans = (data['floorPlanUrls'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['_id'] != null) {
              final updatedProperty = PropertyModel.fromJson(data);
              newFloorPlans = updatedProperty.floorPlanUrls;
            }
          } else if (response['data'] is List) {
            newFloorPlans = (response['data'] as List)
                .map((e) => e.toString())
                .toList();
          }

          if (newFloorPlans != null) {
            floorPlans.value = newFloorPlans;
            property.value =
                currentProperty.copyWith(floorPlanUrls: newFloorPlans);
            property.refresh();
          }
        }

        // Fetch refreshed property details using property id
        await fetchPropertyDetails(currentProperty.id);

        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("uploadFloorPlanPhotos", e);
      AppSnackBar.error("Failed to upload floor plan: $e");
    } finally {
      isUploadingFloorPlan.value = false;
    }
  }

  void confirmDeleteFloorPlan(String photoUrl) {
    ConfirmActionDialog.show(
      title: 'Remove Floor Plan',
      message: 'Are you sure you want to remove this floor plan?',
      confirmLabel: ConstString.delete,
      onConfirm: () => deleteFloorPlan(photoUrl),
    );
  }

  Future<void> deleteFloorPlan(String photoUrl) async {
    final currentProperty = property.value;
    if (currentProperty == null || currentProperty.id.isEmpty) {
      AppSnackBar.error('Property not loaded');
      return;
    }

    if (isDeletingFloorPlan.value) return;
    isDeletingFloorPlan.value = true;

    try {
      String cleanPhotoUrl = photoUrl;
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

      final url =
          "${AppApiUrl.instance.properties}/${currentProperty.id}/floor-plans";

      final response = await ApiServices.instance.deleteServices(
        url: url,
        body: {
          "photoUrl": cleanPhotoUrl,
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 204)) {
        // Remove locally immediately for real-time responsiveness
        floorPlans.removeWhere((item) =>
            item == photoUrl ||
            item == cleanPhotoUrl ||
            item.endsWith(cleanPhotoUrl) ||
            cleanPhotoUrl.endsWith(item));
        floorPlans.refresh();

        final updatedList = List<String>.from(currentProperty.floorPlanUrls)
          ..removeWhere((item) =>
              item == photoUrl ||
              item == cleanPhotoUrl ||
              item.endsWith(cleanPhotoUrl) ||
              cleanPhotoUrl.endsWith(item));
        property.value = currentProperty.copyWith(floorPlanUrls: updatedList);
        property.refresh();

        if (response['data'] != null) {
          List<String>? newFloorPlans;
          if (response['data'] is Map<String, dynamic>) {
            final data = response['data'] as Map<String, dynamic>;
            if (data['floorPlanPhotos'] is List) {
              newFloorPlans = (data['floorPlanPhotos'] as List)
                  .map((e) => e.toString())
                  .toList();
            } else if (data['floorPlanUrls'] is List) {
              newFloorPlans = (data['floorPlanUrls'] as List)
                  .map((e) => e.toString())
                  .toList();
            }
          } else if (response['data'] is List) {
            newFloorPlans = (response['data'] as List)
                .map((e) => e.toString())
                .toList();
          }

          if (newFloorPlans != null) {
            floorPlans.value = newFloorPlans;
            property.value =
                currentProperty.copyWith(floorPlanUrls: newFloorPlans);
            property.refresh();
          }
        }

        final message = response['message']?.toString() ??
            'Floor plan removed successfully';
        AppSnackBar.success(message);

        // Fetch refreshed property details in background
        fetchPropertyDetails(currentProperty.id);
        if (Get.isRegistered<PropertiesController>()) {
          Get.find<PropertiesController>().fetchProperties();
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      }
    } catch (e) {
      errorLog("deleteFloorPlan", e);
      AppSnackBar.error("Failed to delete floor plan: $e");
    } finally {
      isDeletingFloorPlan.value = false;
    }
  }

  void removeFloorPlan(int index) {
    if (index >= 0 && index < floorPlans.length) {
      final photoUrl = floorPlans[index];
      confirmDeleteFloorPlan(photoUrl);
    }
  }

  void notifyComingSoon(String feature) {
    if (feature == ConstString.call) {
      openTenantCall();
      return;
    }
    if (feature == ConstString.message) {
      openTenantMessage();
      return;
    }
    AppSnackBar.message('$feature coming soon');
  }

  Future<void> openTenantMessage() async {
    final tenant = selectedTenant.value;
    if (tenant == null || tenant.id.isEmpty) {
      AppSnackBar.error('Tenant not available for messaging');
      return;
    }
    await ChatNavigator.openChatWithParticipant(
      participantId: tenant.id,
      participantName: tenant.fullName,
      avatarUrl: tenant.avatarUrl,
    );
  }

  Future<void> openTenantCall() async {
    final phone = selectedTenant.value?.phone;
    await openPhoneDialer(phone);
  }

  void viewRent(String feature) => Get.toNamed("");

  void openUnitDetail(UnitDetailModel unitSummary) {
    final unitController = Get.put(UnitDetailController());
    unitController.loadUnit(propertyName: property.value?.name ?? '', unitSummary: unitSummary);
    Get.toNamed(AppRoutes.unitDetailScreen);
  }
}
