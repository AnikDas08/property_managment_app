// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/controller/property_detail_controller.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../Properties/controller/properties_controller.dart';
import '../../Properties/model/properties_filter.dart';
import '../Tenant/widget/upload_document_bottom_sheet.dart';
import '../UnitDetail/controller/unit_detail_controller.dart';
import '../model/property_detail_model.dart';
import '../model/service_model.dart';

class PropertyDetailController extends GetxController {
  final Rx<PropertyModel?> property = Rx<PropertyModel?>(null);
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
  final Rx<String?> editingPhotoPath = Rx<String?>(null);
  final isSavingService = false.obs;

  final RxList<KeySetModel> editingKeySets = <KeySetModel>[].obs;
  final RxList<TenantNoteModel> tenantNotesRx = <TenantNoteModel>[].obs;
  final noteTextController = TextEditingController();
  final RxList<TenantDocumentModel> tenantDocumentsRx = <TenantDocumentModel>[].obs;

  final Rx<UnitModel?> inviteUnit = Rx<UnitModel?>(null);
  final inviteEmailController = TextEditingController();
  final invitePersonalMessageController = TextEditingController();
  final flatRentController = TextEditingController();
  final Rx<DateTime?> leaseStartDate = Rx<DateTime?>(null);
  final Rx<DateTime?> leaseEndDate = Rx<DateTime?>(null);
  final securityDepositController = TextEditingController();
  final advanceRentController = TextEditingController();
  final Rx<DepositScheme?> inviteDepositScheme = Rx<DepositScheme?>(null);
  final protectionReferenceController = TextEditingController();
  final isSendingInvite = false.obs;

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
    selectedTabIndex.value = 0;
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

        property.value = PropertyModel.fromJson(data);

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
              stats['formattedTotalRent']?.toString() ?? '';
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

  void openTenantDetails(PropertyTenantModel tenant) {
    selectedTenant.value = TenantDetailModel(
      id: tenant.id,
      fullName: tenant.name,
      avatarUrl: tenant.avatarUrl,
      isActive: tenant.isActive,
      unitLabel: tenant.unitLabel,
      propertyName: property.value?.name ?? '',
      dateOfBirth: '18 Apr 1992',
      nid: '4859217360',
      email: tenant.email,
      phone: tenant.phone ?? '',
      emergencyContact: tenant.emergencyContact ?? '',
      address: tenant.address ??
          (tenant.unitLabel.isNotEmpty
              ? '${tenant.unitLabel}, ${property.value?.address ?? ''}'
              : (property.value?.address ?? '')),
      nidProofFileName: 'NID Proof.jpg',
      depositSummary: tenant.securityDeposit != null
          ? 'Deposited £${tenant.securityDeposit!.toStringAsFixed(0)} · ${tenant.depositProtectionScheme ?? 'Protected'}'
          : 'Deposited £${tenant.rent.toStringAsFixed(0)} · Protected',
      keysSummary: 'Assigned to ${tenant.name}',
      buildingInfoSummary:
          '${property.value?.name ?? ''} · ${tenant.unitLabel}',
      documentsCount: 0,
      latestNoteSummary: tenant.personalMessage ?? 'Tenant lease active.',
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

  void openLeaseAgreement() => Get.toNamed(AppRoutes.leaseAgreementScreen);

  void openNidDocument() => Get.toNamed(AppRoutes.nidDocumentScreen);

  void openDeposit() => Get.toNamed(AppRoutes.tenantDepositScreen);

  void openPaymentsHistory() => Get.toNamed(AppRoutes.tenantPaymentsHistoryScreen);

  void openKeys() => Get.toNamed(AppRoutes.tenantKeysScreen);

  void openEditKeys() {
    editingKeySets.value = selectedTenant.value?.keySets.map((k) => KeySetModel(
          id: k.id,
          keyType: k.keyType,
          quantity: k.quantity,
          location: k.location,
          heldBy: k.heldBy,
        )).toList() ?? [];
    Get.toNamed(AppRoutes.tenantEditKeysScreen);
  }

  void updateEditingKeyField(String id, {String? keyType, int? quantity, String? location, String? heldBy}) {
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

  void removeEditingKeySet(String id) => editingKeySets.removeWhere((k) => k.id == id);

  void addEditingKeySet() {
    editingKeySets.add(KeySetModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      keyType: '',
      quantity: 1,
      location: '',
      heldBy: '',
    ));
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  void saveKeys() {
    final tenant = selectedTenant.value;
    if (tenant == null) return;
    selectedTenant.value = TenantDetailModel(
      id: tenant.id,
      fullName: tenant.fullName,
      avatarUrl: tenant.avatarUrl,
      isActive: tenant.isActive,
      unitLabel: tenant.unitLabel,
      propertyName: tenant.propertyName,
      dateOfBirth: tenant.dateOfBirth,
      nid: tenant.nid,
      email: tenant.email,
      phone: tenant.phone,
      emergencyContact: tenant.emergencyContact,
      address: tenant.address,
      nidProofFileName: tenant.nidProofFileName,
      depositSummary: tenant.depositSummary,
      keysSummary: '${editingKeySets.length} keys assigned · ${editingKeySets.isNotEmpty ? editingKeySets.first.keyType : ''}',
      buildingInfoSummary: tenant.buildingInfoSummary,
      documentsCount: tenant.documentsCount,
      latestNoteSummary: tenant.latestNoteSummary,
      latestNoteDateLabel: tenant.latestNoteDateLabel,
      leaseAgreement: tenant.leaseAgreement,
      deposit: tenant.deposit,
      paymentsHistory: tenant.paymentsHistory,
      keySets: List.of(editingKeySets),
      notes: tenant.notes,
      documents: tenant.documents,
    );
    AppSnackBar.success('Keys updated');
    Get.back();
  }

  void openNotes() {
    tenantNotesRx.value = List.of(selectedTenant.value?.notes ?? []);
    Get.toNamed(AppRoutes.tenantNotesScreen);
  }

  void openAddNote() {
    noteTextController.clear();
    Get.toNamed(AppRoutes.tenantAddNoteScreen);
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  void saveNote() {
    if (noteTextController.text.trim().isEmpty) return;
    tenantNotesRx.insert(0, TenantNoteModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: noteTextController.text.trim(),
      dateLabel: 'Just now',
      authorLabel: 'You',
    ));
    AppSnackBar.success('Note saved');
    Get.back();
  }

  void confirmDeleteNote(String id) {
    ConfirmActionDialog.show(
      title: ConstString.deleteNote,
      message: ConstString.removeThisNote,
      confirmLabel: ConstString.delete,
      onConfirm: () {
        tenantNotesRx.removeWhere((n) => n.id == id);
        AppSnackBar.success('Note deleted');
      },
    );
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

  void openInviteTenant() {
    inviteUnit.value = null;
    inviteEmailController.clear();
    invitePersonalMessageController.clear();
    flatRentController.clear();
    leaseStartDate.value = null;
    leaseEndDate.value = null;
    securityDepositController.clear();
    advanceRentController.clear();
    inviteDepositScheme.value = null;
    protectionReferenceController.clear();
    Get.toNamed(AppRoutes.inviteTenantStep1Screen);
  }

  bool get canProceedInviteStep1 => inviteUnit.value != null && inviteEmailController.text.trim().isNotEmpty;

  bool get canProceedInviteStep2 => flatRentController.text.trim().isNotEmpty && leaseStartDate.value != null && leaseEndDate.value != null;

  void goToInviteStep2() {
    if (!canProceedInviteStep1) return;
    Get.toNamed(AppRoutes.inviteTenantStep2Screen);
  }

  void goToInviteStep3() {
    if (!canProceedInviteStep2) return;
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

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> sendInvitation() async {
    isSendingInvite.value = true;
    await Future.delayed(const Duration(seconds: 1));
    isSendingInvite.value = false;
    AppSnackBar.success('Invitation sent to ${inviteEmailController.text.trim()}');
    Get.until((route) => route.settings.name == AppRoutes.propertyDetailScreen);
  }

  Future<void> fetchServices() async {
    updateServicesForSelectedFlat();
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
      final gasSupplier = gas?['supplier']?.toString() ?? 'British Gas';
      final gasMprn = gas?['mprn']?.toString() ?? '1234567890';
      final gasLocation = gas?['location']?.toString() ?? 'Kitchen under sink';
      final gasShutOff = gas?['shutOff']?.toString() ?? 'Red lever switch';
      final gasHelpline = gas?['helpline']?.toString() ?? '08000480202';
      final gasNotes =
          gas?['notes']?.toString() ?? 'Annual inspection due next month';
      final gasPhoto =
          gas?['meterPhoto']?.toString() ?? 'assets/images/service_gas.png';
      final gasSummary =
          '$gasSupplier (Smart Meter: $gasMprn) · MPRN $gasMprn';

      list.add(
        ServiceModel(
          type: ServiceType.gas,
          photoPath: gasPhoto,
          summaryLine: gasSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: gasSupplier),
            ServiceFieldModel(key: 'mprn', label: 'MPRN', value: gasMprn),
            ServiceFieldModel(
                key: 'location', label: 'Location', value: gasLocation),
            ServiceFieldModel(
                key: 'shutoff', label: 'Shut-off', value: gasShutOff),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: gasHelpline),
            ServiceFieldModel(
                key: 'tariff',
                label: 'Tariff / Notes',
                value: gasNotes,
                isMultiline: true),
          ],
        ),
      );

      // 2. Electricity
      final elec = utilData['electricity'] is Map<String, dynamic>
          ? utilData['electricity'] as Map<String, dynamic>
          : null;
      final elecSupplier = elec?['supplier']?.toString() ?? 'EDF Energy';
      final elecMpan = elec?['mprn']?.toString() ?? '8877665544';
      final elecLocation =
          elec?['location']?.toString() ?? 'Hallway meter cupboard';
      final elecConsumer = elec?['consumerUnit']?.toString() ??
          'High on wall next to entrance';
      final elecHelpline = elec?['helpline']?.toString() ?? '03332005100';
      final elecNotes = elec?['notes']?.toString() ?? 'Smart meter installed';
      final elecPhoto = elec?['meterPhoto']?.toString() ??
          'assets/images/service_electricity.png';
      final elecSummary = '$elecSupplier (MPAN: $elecMpan)';

      list.add(
        ServiceModel(
          type: ServiceType.electricity,
          photoPath: elecPhoto,
          summaryLine: elecSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: elecSupplier),
            ServiceFieldModel(key: 'mpan', label: 'MPAN', value: elecMpan),
            ServiceFieldModel(
                key: 'location', label: 'Location', value: elecLocation),
            ServiceFieldModel(
                key: 'consumer_unit',
                label: 'Consumer unit',
                value: elecConsumer),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: elecHelpline),
            ServiceFieldModel(
                key: 'tariff',
                label: 'Tariff / Notes',
                value: elecNotes,
                isMultiline: true),
          ],
        ),
      );

      // 3. Water
      final water = utilData['water'] is Map<String, dynamic>
          ? utilData['water'] as Map<String, dynamic>
          : null;
      final waterSupplier = water?['supplier']?.toString() ?? 'Thames Water';
      final waterMeter = water?['meterNumber']?.toString() ?? 'WTR-445566';
      final waterStopcock = water?['stopcock']?.toString() ??
          'Under kitchen sink on right wall';
      final waterValve =
          water?['streetValve']?.toString() ?? 'Outside pavement cover #14';
      final waterHelpline = water?['helpline']?.toString() ?? '08003169800';
      final waterNotes = water?['notes']?.toString() ?? 'Stopcock turns freely';
      final waterPhoto =
          water?['meterPhoto']?.toString() ?? 'assets/images/service_water.png';
      final waterSummary =
          '$waterSupplier (Account: $waterMeter) · Meter $waterMeter';

      list.add(
        ServiceModel(
          type: ServiceType.water,
          photoPath: waterPhoto,
          summaryLine: waterSummary,
          fields: [
            ServiceFieldModel(
                key: 'supplier', label: 'Supplier', value: waterSupplier),
            ServiceFieldModel(
                key: 'account', label: 'Account / Meter', value: waterMeter),
            ServiceFieldModel(
                key: 'stopcock', label: 'Stopcock', value: waterStopcock),
            ServiceFieldModel(
                key: 'street_valve',
                label: 'Street valve',
                value: waterValve),
            ServiceFieldModel(
                key: 'helpline', label: 'Helpline', value: waterHelpline),
            ServiceFieldModel(
                key: 'tariff',
                label: 'Tariff / Notes',
                value: waterNotes,
                isMultiline: true),
          ],
        ),
      );

      // 4. Wi-Fi
      final wifi = utilData['wifi'] is Map<String, dynamic>
          ? utilData['wifi'] as Map<String, dynamic>
          : null;
      final wifiProvider = wifi?['provider']?.toString() ?? 'Virgin Media';
      final wifiNetwork = wifi?['network']?.toString() ?? 'VM483920_5G';
      final wifiPassword = wifi?['password']?.toString() ?? 'MyWifiPassword99';
      final wifiRouter =
          wifi?['router']?.toString() ?? 'Living room TV console';
      final wifiHelpline =
          wifi?['supportNumber']?.toString() ?? '03454541111';
      final wifiNotes =
          wifi?['notes']?.toString() ?? 'Hub 5 with 1Gbps connection';
      final wifiPhoto =
          wifi?['routerPhoto']?.toString() ?? 'assets/images/service_wifi.png';
      final wifiSummary = '$wifiProvider · $wifiNotes';

      list.add(
        ServiceModel(
          type: ServiceType.wifi,
          photoPath: wifiPhoto,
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
                key: 'support', label: 'Support', value: wifiHelpline),
            ServiceFieldModel(
                key: 'speed',
                label: 'Speed / Notes',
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
    final councilAuthority =
        council?['authority']?.toString() ?? 'Westminster City Council';
    String councilTaxBand = council?['taxBand']?.toString() ??
        property.value?.councilTaxBand?.label ??
        'Band D';
    if (councilTaxBand.toLowerCase().startsWith('band_')) {
      councilTaxBand =
          'Band ${councilTaxBand.substring(5).toUpperCase()}';
    } else if (!councilTaxBand.toLowerCase().contains('band')) {
      councilTaxBand = 'Band ${councilTaxBand.toUpperCase()}';
    }
    final councilRef = council?['reference']?.toString() ?? 'WCC-8941029';
    final councilContact = council?['contact']?.toString() ?? '020 7641 6000';
    final councilBins =
        council?['bins']?.toString() ?? 'Waste Tue · Recycling Fri';
    final councilPhoto = council?['councilPhoto']?.toString() ??
        'assets/images/service_council.png';
    final councilSummary = '$councilTaxBand · $councilAuthority';

    list.add(
      ServiceModel(
        type: ServiceType.council,
        photoPath: councilPhoto,
        summaryLine: councilSummary,
        fields: [
          ServiceFieldModel(
              key: 'authority', label: 'Authority', value: councilAuthority),
          ServiceFieldModel(
              key: 'tax_band',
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
    final parkingType =
        parking?['parkingType']?.toString() ?? 'Secure underground';
    final parkingAllocated = parking?['allocatedCount']?.toString() ?? '4';
    final parkingSpace = parking?['space']?.toString() ?? 'Bays 1 to 4';
    final parkingPermit = parking?['permit']?.toString() ?? 'PL-BAY-01 to 04';
    final parkingNotes = parking?['notes']?.toString() ??
        'Automated fob gate, EV charge points';
    final parkingPhoto = parking?['parkingPhoto']?.toString() ??
        'assets/images/service_parking.png';
    final parkingSummary =
        '$parkingType · $parkingAllocated Allocated Bay(s)';

    list.add(
      ServiceModel(
        type: ServiceType.parking,
        photoPath: parkingPhoto,
        summaryLine: parkingSummary,
        fields: [
          ServiceFieldModel(key: 'type', label: 'Type', value: parkingType),
          ServiceFieldModel(
              key: 'spaces', label: 'Spaces / Bays', value: parkingSpace),
          ServiceFieldModel(
              key: 'permit', label: 'Permit', value: parkingPermit),
          ServiceFieldModel(
              key: 'allocated',
              label: 'Allocated count',
              value: parkingAllocated),
          ServiceFieldModel(
              key: 'access',
              label: 'Access / Notes',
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
    editingPhotoPath.value = service.photoPath;
    Get.toNamed(AppRoutes.serviceEditScreen);
  }

  Future<void> pickServicePhoto() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) editingPhotoPath.value = file.path;
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) editingPhotoPath.value = file.path;
      },
    );
  }

  // TODO: Replace with Dio API call once backend endpoint is ready.
  Future<void> saveServiceEdit() async {
    final current = selectedService.value;
    if (current == null) return;
    isSavingService.value = true;
    await Future.delayed(const Duration(milliseconds: 600));

    final updated = ServiceModel(
      type: current.type,
      photoPath: editingPhotoPath.value,
      fields: editingFields.map((f) => f.copy()).toList(),
    );
    final index = services.indexWhere((s) => s.type == current.type);
    if (index != -1) services[index] = updated;
    selectedService.value = updated;

    isSavingService.value = false;
    AppSnackBar.success('${current.type.label} info updated');
    Get.back();
  }

  Future<void> addPropertyPhoto() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) _appendPropertyPhoto(file.path);
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) _appendPropertyPhoto(file.path);
      },
    );
  }

  void _appendPropertyPhoto(String path) {
    final current = property.value;
    if (current == null) return;
    property.value = current.copyWith(photoUrls: [...current.photoUrls, path]);
  }

  void setPhotoAsCover(int index) {
    final current = property.value;
    if (current == null) return;
    final list = List<String>.of(current.photoUrls);
    final photo = list.removeAt(index);
    list.insert(0, photo);
    property.value = current.copyWith(photoUrls: list);
  }

  void removePropertyPhoto(int index) {
    final current = property.value;
    if (current == null) return;
    final list = List<String>.of(current.photoUrls)..removeAt(index);
    property.value = current.copyWith(photoUrls: list);
  }

  Future<void> addFloorPlan() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) _appendFloorPlan(file.path);
      },
      onGallery: () async {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) _appendFloorPlan(file.path);
      },
    );
  }

  void _appendFloorPlan(String path) {
    final current = property.value;
    if (current == null) return;
    property.value = current.copyWith(floorPlanUrls: [...current.floorPlanUrls, path]);
  }

  void removeFloorPlan(int index) {
    final current = property.value;
    if (current == null) return;
    final list = List<String>.of(current.floorPlanUrls)..removeAt(index);
    property.value = current.copyWith(floorPlanUrls: list);
  }

  void notifyComingSoon(String feature) => Get.toNamed(AppRoutes.chatDetailScreen);
  void viewRent(String feature) => Get.toNamed("");

  void openUnitDetail(UnitDetailModel unitSummary) {
    final unitController = Get.put(UnitDetailController());
    unitController.loadUnit(propertyName: property.value?.name ?? '', unitSummary: unitSummary);
    Get.toNamed(AppRoutes.unitDetailScreen);
  }
}
