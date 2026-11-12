// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/controller/finance_controller.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../models/property_model.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../widget/ReceiptPdfGenerator/receipt_pdf_generator.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../model/finance_reference_model.dart';
import '../model/finance_summary_model.dart';
import '../model/transaction_model.dart';

class FinanceController extends GetxController {
  final Rx<FinanceTab> selectedTab = FinanceTab.all.obs;
  final RxMap<FinanceTab, FinanceSummaryModel> summaryByTab = <FinanceTab, FinanceSummaryModel>{}.obs;
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final RxList<TransactionModel> historyTransactions = <TransactionModel>[].obs;
  final RxBool showPaidTab = false.obs; // false = Outstanding, true = Paid
  final RxBool isLoadingHistory = false.obs;
  final RxBool isLoadingMoreHistory = false.obs;
  final RxBool historyHasMore = true.obs;
  int _historyPage = 1;
  static const int _historyLimit = 20;
  final RxBool isLoadingRecordPayment = false.obs;
  final RxList<TransactionModel> recordPaymentBills = <TransactionModel>[].obs;
  final RxMap<String, List<TransactionModel>> recordPaymentGrouped =
      <String, List<TransactionModel>>{}.obs;
  final RxMap<String, String> recordPaymentDueLabels = <String, String>{}.obs;
  final RxDouble recordPaymentOutstandingTotal = 0.0.obs;
  final RxInt recordPaymentDueCount = 0.obs;
  final Rx<TransactionModel?> selectedTransaction = Rx<TransactionModel?>(null);

  final RxList<PropertyModel> financeProperties = <PropertyModel>[].obs;

  final Rx<ChargeType?> chargeType = Rx<ChargeType?>(null);
  final Rx<BilledTo> billedTo = BilledTo.allTenantsOnUnit.obs;
  final Rx<PropertyModel?> chargeProperty = Rx<PropertyModel?>(null);
  final Rx<UnitModel?> chargeUnit = Rx<UnitModel?>(null);
  final Rx<TenantModel?> chargeTenant = Rx<TenantModel?>(null);
  final chargeAmountController = TextEditingController();
  final Rx<DateTime?> chargeDueDate = Rx<DateTime?>(null);
  final chargeDescriptionController = TextEditingController();
  final canSubmitChargeRx = false.obs;
  final isSubmittingCharge = false.obs;

  final RxSet<String> selectedReminderIds = <String>{}.obs;
  final reminderMessageController = TextEditingController();
  final isSendingReminder = false.obs;

  final RxSet<String> selectedPaymentIds = <String>{}.obs;
  final Rx<DateTime?> paymentReceivedOn = Rx<DateTime?>(null);
  final Rx<PaymentMethod> paymentMethod = PaymentMethod.bankTransfer.obs;
  final paymentReferenceController = TextEditingController();
  final paymentAmountReceivedController = TextEditingController();
  final paymentNotesController = TextEditingController();
  final receiptSentToTenant = false.obs;
  final isSubmittingPayment = false.obs;

  final RxBool isLoadingOverview = false.obs;
  String overviewPeriod = '';

  static const FinanceSummaryModel _emptySummary = FinanceSummaryModel(
    collectedAmount: 0,
    expectedAmount: 0,
    collectedPercentage: 0,
    paidCount: 0,
    outstandingCount: 0,
    stats: [],
  );

  FinanceSummaryModel get currentSummary =>
      summaryByTab[selectedTab.value] ?? _emptySummary;

  List<TransactionModel> get currentTabTransactions {
    if (selectedTab.value == FinanceTab.all) return transactions;
    final category = selectedTab.value == FinanceTab.rent ? TransactionCategory.rent : TransactionCategory.charge;
    return transactions.where((t) => t.category == category).toList();
  }

  List<TransactionModel> get historyFilteredTransactions {
    if (selectedTab.value == FinanceTab.all) return historyTransactions;
    final category = selectedTab.value == FinanceTab.rent
        ? TransactionCategory.rent
        : TransactionCategory.charge;
    return historyTransactions.where((t) => t.category == category).toList();
  }

  List<TransactionModel> get outstandingTransactions => transactions.where((t) => t.status != TransactionStatus.paid).toList();

  Map<String, List<TransactionModel>> get outstandingByProperty {
    final map = <String, List<TransactionModel>>{};
    for (final t in outstandingTransactions) {
      map.putIfAbsent(t.propertyName, () => []).add(t);
    }
    return map;
  }

  double get totalOutstandingAmount => outstandingTransactions.fold(0, (sum, t) => sum + t.amount);
  int get outstandingTenantCount => outstandingTransactions.length;
  List<TransactionModel> get selectedPaymentTransactions {
    final source = recordPaymentBills.isNotEmpty ? recordPaymentBills : transactions;
    return source.where((t) => selectedPaymentIds.contains(t.id)).toList();
  }

  double get selectedPaymentTotal =>
      selectedPaymentTransactions.fold(0, (sum, t) => sum + t.amount);
  bool get canSubmitPayment =>
      selectedPaymentIds.isNotEmpty && paymentReceivedOn.value != null;

  @override
  void onInit() {
    super.onInit();
    fetchSummaries();
    fetchTransactions();
    fetchFinanceProperties();
    chargeAmountController.addListener(_validateCharge);
    chargeDescriptionController.addListener(_validateCharge);
    ever(chargeType, (_) => _validateCharge());
    ever(billedTo, (_) => _validateCharge());
    ever(chargeProperty, (_) => _validateCharge());
    ever(chargeUnit, (_) => _validateCharge());
    ever(chargeTenant, (_) => _validateCharge());
    ever(chargeDueDate, (_) => _validateCharge());
  }

  @override
  void onClose() {
    chargeAmountController.dispose();
    chargeDescriptionController.dispose();
    reminderMessageController.dispose();
    paymentReferenceController.dispose();
    paymentAmountReceivedController.dispose();
    paymentNotesController.dispose();
    super.onClose();
  }

  void selectTab(FinanceTab tab) => selectedTab.value = tab;

  void selectHistoryTab(bool isPaid) {
    if (showPaidTab.value == isPaid) return;
    showPaidTab.value = isPaid;
    fetchHistoryTransactions(reset: true);
  }

  void openTransactionHistory() {
    showPaidTab.value = false;
    fetchHistoryTransactions(reset: true);
    Get.toNamed(AppRoutes.transactionHistoryScreen);
  }

  void openTransactionDetail(TransactionModel transaction) {
    selectedTransaction.value = transaction;
    Get.toNamed(transaction.status == TransactionStatus.paid
        ? AppRoutes.paymentRecordDetailScreen
        : AppRoutes.rentDueDetailScreen);
  }

  void _validateCharge() {
    canSubmitChargeRx.value = chargeType.value != null &&
        chargeProperty.value != null &&
        chargeUnit.value != null &&
        chargeTenant.value != null &&
        chargeAmountController.text.trim().isNotEmpty &&
        chargeDueDate.value != null &&
        chargeDescriptionController.text.trim().isNotEmpty;
  }

  Future<void> fetchFinanceProperties() async {
    try {
      final results = await Future.wait([
        ApiServices.instance.getServices(
          AppApiUrl.instance.financeRecordPayment,
        ),
        ApiServices.instance.getServices(AppApiUrl.instance.tenants),
      ]);

      final recordPaymentResponse = results[0];
      final tenantsResponse = results[1];

      final tenantsByFlat = <String, List<TenantModel>>{};
      if (tenantsResponse != null && tenantsResponse['success'] == true) {
        final list = tenantsResponse['data'] as List<dynamic>? ?? [];
        for (final item in list.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          final tenant = map['tenant'] is Map
              ? Map<String, dynamic>.from(map['tenant'] as Map)
              : <String, dynamic>{};
          final flat = map['flat'] is Map
              ? Map<String, dynamic>.from(map['flat'] as Map)
              : <String, dynamic>{};
          final flatId = flat['_id']?.toString() ??
              flat['id']?.toString() ??
              (map['flat'] is String ? map['flat'].toString() : '');
          final tenantId =
              tenant['_id']?.toString() ?? tenant['id']?.toString() ?? '';
          final tenantName = tenant['name']?.toString() ?? '';
          if (flatId.isEmpty || tenantId.isEmpty || tenantName.isEmpty) {
            continue;
          }
          tenantsByFlat.putIfAbsent(flatId, () => []).add(
                TenantModel(
                  id: tenantId,
                  name: tenantName,
                  avatarUrl: tenant['profileImage']?.toString(),
                ),
              );
        }
      }

      final properties = <PropertyModel>[];
      if (recordPaymentResponse != null &&
          recordPaymentResponse['success'] == true) {
        final data = recordPaymentResponse['data'];
        final filterOptions = data is Map && data['filterOptions'] is Map
            ? Map<String, dynamic>.from(data['filterOptions'] as Map)
            : <String, dynamic>{};
        final propertyList =
            filterOptions['properties'] as List<dynamic>? ?? [];
        final flatList = filterOptions['flats'] as List<dynamic>? ?? [];

        for (final propertyRaw in propertyList.whereType<Map>()) {
          final property = Map<String, dynamic>.from(propertyRaw);
          final propertyId =
              property['_id']?.toString() ?? property['id']?.toString() ?? '';
          if (propertyId.isEmpty) continue;

          final units = <UnitModel>[];
          for (final flatRaw in flatList.whereType<Map>()) {
            final flat = Map<String, dynamic>.from(flatRaw);
            final flatPropertyId = flat['property']?.toString() ?? '';
            if (flatPropertyId != propertyId) continue;
            final flatId =
                flat['_id']?.toString() ?? flat['id']?.toString() ?? '';
            if (flatId.isEmpty) continue;
            final unitName = flat['unitName']?.toString() ?? 'Unit';
            final floor = flat['floor'];
            final label = floor == null ? unitName : '$unitName · Floor $floor';
            units.add(
              UnitModel(
                id: flatId,
                label: label,
                tenants: tenantsByFlat[flatId] ?? const [],
              ),
            );
          }

          properties.add(
            PropertyModel(
              id: propertyId,
              name: property['propertyName']?.toString() ??
                  property['title']?.toString() ??
                  property['streetAddress']?.toString() ??
                  'Property',
              units: units,
            ),
          );
        }
      }

      financeProperties.value = properties;
    } catch (e) {
      errorLog('fetchFinanceProperties', e);
    }
  }

  void openAddCharge() {
    chargeType.value = null;
    billedTo.value = BilledTo.specificTenant;
    chargeProperty.value = null;
    chargeUnit.value = null;
    chargeTenant.value = null;
    chargeAmountController.clear();
    chargeDueDate.value = null;
    chargeDescriptionController.clear();
    canSubmitChargeRx.value = false;
    fetchFinanceProperties();
    Get.toNamed(AppRoutes.addChargeScreen);
  }

  void openPaymentReminder() {
    selectedReminderIds.clear();
    reminderMessageController.clear();
    fetchTransactions();
    Get.toNamed(AppRoutes.paymentReminderScreen);
  }

  void openRecordPaymentStep1() {
    selectedPaymentIds.clear();
    _resetPaymentDetailsForm();
    fetchRecordPaymentData();
    Get.toNamed(AppRoutes.recordPaymentSelectScreen);
  }

  Future<void> fetchRecordPaymentData() async {
    isLoadingRecordPayment.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.financeRecordPayment,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is! Map) return;

        final summary = data['summary'] is Map
            ? Map<String, dynamic>.from(data['summary'] as Map)
            : <String, dynamic>{};
        recordPaymentOutstandingTotal.value = _asDouble(
          summary['totalOutstanding'] ?? summary['overallOutstanding'],
        );
        recordPaymentDueCount.value = _asInt(
          summary['totalDueCount'] ?? summary['overallDueCount'],
        );

        final groups = data['groupedBills'] as List<dynamic>? ?? [];
        final grouped = <String, List<TransactionModel>>{};
        final dueLabels = <String, String>{};
        final flatBills = <TransactionModel>[];

        for (final group in groups.whereType<Map>()) {
          final map = Map<String, dynamic>.from(group);
          final title = (map['title']?.toString().trim().isNotEmpty == true
                  ? map['title'].toString()
                  : map['propertyName']?.toString()) ??
              'Property';
          final groupPropertyId = map['propertyId']?.toString() ?? '';
          final dueLabel = map['dueLabel']?.toString() ??
              '${_asInt(map['dueCount'])} due';
          dueLabels[title] = dueLabel;

          final bills = <TransactionModel>[];
          for (final bill in (map['bills'] as List<dynamic>? ?? [])) {
            if (bill is! Map) continue;
            final tx = _transactionFromRecordPaymentBill(
              Map<String, dynamic>.from(bill),
              fallbackPropertyName: title,
              fallbackPropertyId: groupPropertyId,
            );
            if (tx.id.isEmpty) continue;
            bills.add(tx);
            flatBills.add(tx);
          }
          if (bills.isNotEmpty) grouped[title] = bills;
        }

        recordPaymentGrouped.value = grouped;
        recordPaymentDueLabels.value = dueLabels;
        recordPaymentBills.value = flatBills;
      }
    } catch (e) {
      errorLog('fetchRecordPaymentData', e);
    } finally {
      isLoadingRecordPayment.value = false;
    }
  }

  TransactionModel _transactionFromRecordPaymentBill(
    Map<String, dynamic> json, {
    required String fallbackPropertyName,
    String fallbackPropertyId = '',
  }) {
    final tenant = json['tenant'] is Map
        ? Map<String, dynamic>.from(json['tenant'] as Map)
        : <String, dynamic>{};
    final property = json['property'] is Map
        ? Map<String, dynamic>.from(json['property'] as Map)
        : <String, dynamic>{};
    final flat = json['flat'] is Map
        ? Map<String, dynamic>.from(json['flat'] as Map)
        : <String, dynamic>{};
    final avatarPath = tenant['profileImage']?.toString() ?? '';
    final dueDate = json['formattedDueDate']?.toString().trim() ?? '';
    final description = json['description']?.toString().trim() ?? '';
    final displayType = json['displayType']?.toString().trim() ?? '';
    final periodMonth = json['formattedPeriodMonth']?.toString().trim() ??
        json['periodMonth']?.toString() ??
        '';
    final propertyId = property['_id']?.toString() ??
        property['id']?.toString() ??
        fallbackPropertyId;
    final flatId = flat['_id']?.toString() ?? flat['id']?.toString() ?? '';
    final tenantId =
        tenant['_id']?.toString() ?? tenant['id']?.toString() ?? '';

    return TransactionModel(
      id: json['billId']?.toString() ??
          json['_id']?.toString() ??
          json['id']?.toString() ??
          '',
      tenantName: json['tenantName']?.toString() ??
          tenant['name']?.toString() ??
          '',
      tenantAvatarUrl: avatarPath.isEmpty
          ? null
          : AppApiUrl.resolveImageUrl(avatarPath),
      propertyName: fallbackPropertyName,
      unitLabel: json['unitName']?.toString() ??
          flat['unitName']?.toString() ??
          '',
      typeLabel: description.isNotEmpty ? description : displayType,
      amount: _asDouble(json['dueAmount'] ?? json['amount']),
      dueDateLabel: dueDate.isEmpty ? '' : 'Due $dueDate',
      status: _statusFromRecordPaymentBill(json),
      category: (json['billCategory']?.toString().toLowerCase() ?? '')
              .contains('charge')
          ? TransactionCategory.charge
          : TransactionCategory.rent,
      extraNoteLabel: json['statusLabel']?.toString(),
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      paidOnLabel: json['formattedPaidDate']?.toString(),
      paymentMethodLabel: json['paymentMethodLabel']?.toString(),
      referenceLabel: json['referenceNumber']?.toString(),
      propertyId: propertyId.isEmpty ? null : propertyId,
      flatId: flatId.isEmpty ? null : flatId,
      tenantId: tenantId.isEmpty ? null : tenantId,
      periodMonth: periodMonth,
    );
  }

  TransactionStatus _statusFromRecordPaymentBill(Map<String, dynamic> json) {
    if (json['isPaid'] == true) return TransactionStatus.paid;
    final status = json['status']?.toString().toLowerCase() ?? '';
    if (status == 'paid') return TransactionStatus.paid;
    if (json['isOverdue'] == true ||
        status == 'overdue' ||
        status == 'partial') {
      return TransactionStatus.overdue;
    }
    if (status == 'pending') return TransactionStatus.pending;
    return TransactionStatus.due;
  }

  void startSingleRecordPayment(TransactionModel data) {
    selectedPaymentIds..clear()..add(data.id);
    _resetPaymentDetailsForm();
    Get.toNamed(AppRoutes.recordPaymentDetailsScreen);
  }

  void proceedToPaymentDetails() {
    if (selectedPaymentIds.isEmpty) return;
    _resetPaymentDetailsForm();
    Get.toNamed(AppRoutes.recordPaymentDetailsScreen);
  }

  void _resetPaymentDetailsForm() {
    paymentReceivedOn.value = null;
    paymentMethod.value = PaymentMethod.bankTransfer;
    paymentReferenceController.clear();
    paymentAmountReceivedController.text = selectedPaymentTotal.toStringAsFixed(0);
    paymentNotesController.clear();
    receiptSentToTenant.value = false;
  }

  void togglePaymentSelection(String id) {
    selectedPaymentIds.contains(id) ? selectedPaymentIds.remove(id) : selectedPaymentIds.add(id);
  }

  void selectAllOutstandingForPayment() {
    final source =
        recordPaymentBills.isNotEmpty ? recordPaymentBills : outstandingTransactions;
    selectedPaymentIds.assignAll(source.map((t) => t.id));
  }

  void clearPaymentSelection() => selectedPaymentIds.clear();

  void toggleReminderSelection(String id) {
    selectedReminderIds.contains(id) ? selectedReminderIds.remove(id) : selectedReminderIds.add(id);
  }

  void selectAllReminders() => selectedReminderIds.assignAll(outstandingTransactions.map((t) => t.id));
  void clearReminderSelection() => selectedReminderIds.clear();

  Future<void> pickPaymentReceivedDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ConstColor.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: ConstColor.titleColor,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
            datePickerTheme: const DatePickerThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) paymentReceivedOn.value = picked;
  }

  Future<void> pickChargeDueDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ConstColor.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: ConstColor.titleColor,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
            datePickerTheme: const DatePickerThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) chargeDueDate.value = picked;
  }

  static String formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> submitCharge() async {
    if (isSubmittingCharge.value) return;

    if (chargeType.value == null ||
        chargeProperty.value == null ||
        chargeUnit.value == null ||
        chargeDueDate.value == null ||
        chargeAmountController.text.trim().isEmpty ||
        chargeDescriptionController.text.trim().isEmpty) {
      AppSnackBar.error('Please fill all required fields');
      return;
    }
    if (chargeTenant.value == null) {
      AppSnackBar.error('Please select a tenant');
      return;
    }

    final amount = double.tryParse(chargeAmountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackBar.error('Please enter a valid amount');
      return;
    }

    isSubmittingCharge.value = true;
    try {
      final due = chargeDueDate.value!;
      final dueDate =
          '${due.year.toString().padLeft(4, '0')}-${due.month.toString().padLeft(2, '0')}-${due.day.toString().padLeft(2, '0')}T00:00:00.000Z';

      final body = <String, dynamic>{
        'chargeType': chargeType.value!.apiValue,
        'whoIsBilled': billedTo.value.apiValue,
        'property': chargeProperty.value!.id,
        'flat': chargeUnit.value!.id,
        'tenant': chargeTenant.value!.id,
        'amount': amount,
        'dueDate': dueDate,
        'description': chargeDescriptionController.text.trim(),
      };

      debugPrint('>>> POST ${AppApiUrl.instance.financeCharges} body=$body');

      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.financeCharges,
        body: body,
      );

      debugPrint('>>> finance/charges response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Charge sent successfully',
        );
        unawaited(Future.wait([
          fetchSummaries(),
          fetchTransactions(),
          fetchHistoryTransactions(reset: true),
        ]));
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to send charge',
        );
      }
    } catch (e) {
      errorLog('submitCharge', e);
      AppSnackBar.error('Failed to send charge');
    } finally {
      isSubmittingCharge.value = false;
    }
  }

  Future<void> sendPaymentReminder() async {
    if (isSendingReminder.value) return;

    if (selectedReminderIds.isEmpty) {
      AppSnackBar.error('Please select at least one tenant');
      return;
    }

    final tenantIds = outstandingTransactions
        .where((t) => selectedReminderIds.contains(t.id))
        .map((t) => t.tenantId?.trim() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    if (tenantIds.isEmpty) {
      AppSnackBar.error('Selected tenants are missing tenant id');
      return;
    }

    final customMessage = reminderMessageController.text.trim();
    if (customMessage.isEmpty) {
      AppSnackBar.error('Please enter a reminder message');
      return;
    }

    isSendingReminder.value = true;
    try {
      final body = {
        'tenantIds': tenantIds,
        'customMessage': customMessage,
      };
      debugPrint(
        '>>> POST ${AppApiUrl.instance.financeRemindersSend} body=$body',
      );

      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.financeRemindersSend,
        body: body,
      );

      debugPrint('>>> reminders/send response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ??
              'Reminder sent to ${tenantIds.length} tenant(s)',
        );
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to send reminder',
        );
      }
    } catch (e) {
      errorLog('sendPaymentReminder', e);
      AppSnackBar.error('Failed to send reminder');
    } finally {
      isSendingReminder.value = false;
    }
  }

  Future<void> submitRecordPayment() async {
    debugPrint('>>> submitRecordPayment tapped');
    if (isSubmittingPayment.value) return;

    if (selectedPaymentIds.isEmpty) {
      AppSnackBar.error('Please select at least one payment');
      return;
    }
    if (paymentReceivedOn.value == null) {
      AppSnackBar.error('Please select payment received date');
      return;
    }

    final selected = selectedPaymentTransactions;
    if (selected.isEmpty) {
      AppSnackBar.error('Selected payments not found. Refresh and try again.');
      return;
    }

    isSubmittingPayment.value = true;
    try {
      final paymentDate = paymentReceivedOn.value!;
      final paymentDateStr =
          '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}';
      final reference = paymentReferenceController.text.trim();
      final notes = paymentNotesController.text.trim();

      var successCount = 0;
      String? lastError;

      for (final bill in selected) {
        final propertyId = bill.propertyId ?? '';
        final flatId = bill.flatId ?? '';
        final tenantId = bill.tenantId ?? '';

        if (propertyId.isEmpty || flatId.isEmpty || tenantId.isEmpty) {
          lastError =
              'Missing property/flat/tenant for ${bill.tenantName} (${bill.invoiceNumber})';
          debugPrint('>>> skip bill ${bill.id}: $lastError');
          continue;
        }

        final body = {
          'property': propertyId,
          'flat': flatId,
          'tenant': tenantId,
          'amount': bill.amount,
          'periodMonth': (bill.periodMonth ?? '').isNotEmpty
              ? bill.periodMonth
              : bill.dueDateLabel.replaceFirst('Due ', ''),
          'paymentDate': paymentDateStr,
          'paymentMethod': paymentMethod.value.apiValue,
          'referenceNumber': reference,
          'notes': notes,
          'receiptSentToTenant': receiptSentToTenant.value,
        };

        debugPrint(
          '>>> POST ${AppApiUrl.instance.financeRecordPayment} body=$body',
        );

        final response = await ApiServices.instance.postServices(
          url: AppApiUrl.instance.financeRecordPayment,
          body: body,
        );

        debugPrint('>>> record-payment response=$response');

        if (response != null &&
            (response['success'] == true ||
                response['statusCode'] == 200 ||
                response['statusCode'] == 201)) {
          successCount++;
        } else {
          lastError = response?['message']?.toString() ??
              'Failed to record payment';
        }
      }

      if (successCount > 0) {
        selectedPaymentIds.clear();
        await Future.wait([
          fetchRecordPaymentData(),
          fetchSummaries(),
          fetchHistoryTransactions(reset: true),
          fetchTransactions(),
        ]);
        Get.toNamed(AppRoutes.paymentSuccessScreen);
      } else {
        AppSnackBar.error(lastError ?? 'Failed to record payment');
      }
    } catch (e) {
      errorLog('submitRecordPayment', e);
      debugPrint('>>> submitRecordPayment error: $e');
      AppSnackBar.error('Failed to record payment');
    } finally {
      isSubmittingPayment.value = false;
    }
  }

  Future<void> fetchSummaries() async {
    isLoadingOverview.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.financeOverview,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map) {
          overviewPeriod = data['period']?.toString() ?? '';
          summaryByTab.value = {
            FinanceTab.all: _summaryFromJson(data['all']),
            FinanceTab.rent: _summaryFromJson(data['rent']),
            FinanceTab.charges: _summaryFromJson(data['charges']),
          };
        }
      }
    } catch (e) {
      errorLog('fetchSummaries', e);
    } finally {
      isLoadingOverview.value = false;
    }
  }

  FinanceSummaryModel _summaryFromJson(dynamic raw) {
    if (raw is! Map) return _emptySummary;

    final thisMonth = raw['thisMonth'] is Map
        ? Map<String, dynamic>.from(raw['thisMonth'] as Map)
        : <String, dynamic>{};

    final collected = _asDouble(thisMonth['collected']);
    final expected = _asDouble(thisMonth['expected']);
    final percentage = _asInt(thisMonth['percentage']);
    final dueSoon = _asDouble(raw['dueSoon']);
    final overdue = _asDouble(raw['overdue']);
    final overdueCount = _asInt(raw['overdueCount']);
    final outstanding = _asDouble(raw['outstanding']);
    final paidCount = _asInt(raw['paidCount']);
    final outstandingCount = _asInt(raw['outstandingCount']);

    final overdueLabel =
        overdueCount == 1 ? '1 overdue' : '$overdueCount overdue';

    return FinanceSummaryModel(
      collectedAmount: collected,
      expectedAmount: expected,
      collectedPercentage: percentage,
      paidCount: paidCount,
      outstandingCount: outstandingCount,
      stats: [
        FinanceStatItem(
          label: 'due soon',
          value: _formatMoney(dueSoon),
          color: ConstColor.contractorIconColor,
          bg: ConstColor.contractorIconBg,
        ),
        FinanceStatItem(
          label: overdueLabel,
          value: _formatMoney(overdue),
          color: ConstColor.errorColor,
          bg: ConstColor.errorBg,
        ),
        FinanceStatItem(
          label: 'outstanding',
          value: _formatMoney(outstanding),
          color: ConstColor.bodyColor,
          bg: ConstColor.dividerColor,
        ),
      ],
    );
  }

  double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _asInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _formatMoney(double amount) {
    final whole = amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    final parts = whole.split('.');
    final withCommas = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return parts.length > 1 ? '£$withCommas.${parts[1]}' : '£$withCommas';
  }

  Future<void> fetchTransactions() async {
    final result = await _fetchTransactionsByTab(
      tab: 'outstanding',
      page: 1,
      limit: _historyLimit,
    );
    transactions.value = result.items;
  }

  Future<void> fetchHistoryTransactions({bool reset = true}) async {
    if (reset) {
      if (isLoadingHistory.value) return;
      _historyPage = 1;
      historyHasMore.value = true;
      isLoadingHistory.value = true;
    } else {
      if (isLoadingHistory.value ||
          isLoadingMoreHistory.value ||
          !historyHasMore.value) {
        return;
      }
      isLoadingMoreHistory.value = true;
    }

    try {
      final tab = showPaidTab.value ? 'paid' : 'outstanding';
      final result = await _fetchTransactionsByTab(
        tab: tab,
        page: _historyPage,
        limit: _historyLimit,
      );

      if (reset) {
        historyTransactions.value = result.items;
      } else {
        historyTransactions.addAll(result.items);
      }

      historyHasMore.value = result.hasMore;
      if (result.items.isNotEmpty) {
        _historyPage += 1;
      } else {
        historyHasMore.value = false;
      }
    } finally {
      isLoadingHistory.value = false;
      isLoadingMoreHistory.value = false;
    }
  }

  Future<void> loadMoreHistoryTransactions() =>
      fetchHistoryTransactions(reset: false);

  Future<({List<TransactionModel> items, bool hasMore})> _fetchTransactionsByTab({
    required String tab,
    required int page,
    required int limit,
  }) async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.financeTransactions,
        queryParameters: {
          'tab': tab,
          'page': page,
          'limit': limit,
        },
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        final list = data is Map
            ? (data['transactions'] as List<dynamic>? ?? [])
            : <dynamic>[];
        final items = list
            .whereType<Map>()
            .map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e)))
            .where((t) => t.id.isNotEmpty)
            .toList();

        final meta = response['meta'];
        var hasMore = items.length >= limit;
        if (meta is Map) {
          final currentPage = _asInt(meta['page']);
          final totalPage = _asInt(meta['totalPage']);
          if (totalPage > 0) {
            hasMore = currentPage < totalPage;
          } else {
            final total = _asInt(meta['total']);
            hasMore = page * limit < total;
          }
        }

        return (items: items, hasMore: hasMore);
      }
    } catch (e) {
      errorLog('_fetchTransactionsByTab', e);
    }
    return (items: <TransactionModel>[], hasMore: false);
  }

  final RxBool isCancellingBill = false.obs;
  final RxBool isUndoingPayment = false.obs;

  void cancelBill(String id) {
    ConfirmActionDialog.show(
      title: 'Cancel Bill',
      message: 'This will remove the bill and cannot be undone.',
      confirmLabel: 'Cancel bill',
      onConfirm: () => _cancelBill(id),
    );
  }

  Future<void> _cancelBill(String id) async {
    if (id.isEmpty || isCancellingBill.value) return;
    isCancellingBill.value = true;
    try {
      final url = AppApiUrl.instance.financeBillCancel(id);
      debugPrint('>>> POST $url');
      final response = await ApiServices.instance.postServices(
        url: url,
        body: <String, dynamic>{},
      );
      debugPrint('>>> cancel bill response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        transactions.removeWhere((t) => t.id == id);
        historyTransactions.removeWhere((t) => t.id == id);
        selectedTransaction.value = null;
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Bill cancelled',
        );
        unawaited(Future.wait([
          fetchSummaries(),
          fetchTransactions(),
          fetchHistoryTransactions(reset: true),
        ]));
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to cancel bill',
        );
      }
    } catch (e) {
      errorLog('cancelBill', e);
      AppSnackBar.error('Failed to cancel bill');
    } finally {
      isCancellingBill.value = false;
    }
  }

  void undoPayment(String id) {
    ConfirmActionDialog.show(
      title: 'Undo Payment',
      message: 'This will mark the bill as unpaid again.',
      confirmLabel: 'Undo',
      onConfirm: () => _undoPayment(id),
    );
  }

  Future<void> _undoPayment(String id) async {
    if (id.isEmpty || isUndoingPayment.value) return;
    isUndoingPayment.value = true;
    try {
      final url = AppApiUrl.instance.financeBillUndoPayment(id);
      debugPrint('>>> POST $url');
      final response = await ApiServices.instance.postServices(
        url: url,
        body: <String, dynamic>{},
      );
      debugPrint('>>> undo payment response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        selectedTransaction.value = null;
        Get.back();
        AppSnackBar.success(
          response['message']?.toString() ?? 'Payment undone',
        );
        unawaited(Future.wait([
          fetchSummaries(),
          fetchTransactions(),
          fetchHistoryTransactions(reset: true),
        ]));
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to undo payment',
        );
      }
    } catch (e) {
      errorLog('undoPayment', e);
      AppSnackBar.error('Failed to undo payment');
    } finally {
      isUndoingPayment.value = false;
    }
  }

  Future<void> downloadPaymentReceipt(TransactionModel data) {
    return ReceiptPdfGenerator.generateAndShare(
      documentTitle: 'Payment Receipt - ${data.invoiceNumber}',
      heading: ConstString.amountPaid,
      amountLabel: '£${data.amount.toStringAsFixed(0)}',
      rows: [
        MapEntry(ConstString.tenant, data.tenantName),
        MapEntry(ConstString.property, data.propertyName),
        MapEntry(ConstString.unit, data.unitLabel),
        MapEntry(ConstString.type, data.typeLabel),
        MapEntry(ConstString.dueDate, data.dueDateLabel),
        MapEntry(ConstString.invoiceHash, data.invoiceNumber),
        if (data.paidOnLabel != null) MapEntry(ConstString.paidOn, data.paidOnLabel!),
        if (data.paymentMethodLabel != null) MapEntry(ConstString.paymentMethod, data.paymentMethodLabel!),
        if (data.referenceLabel != null) MapEntry(ConstString.reference, data.referenceLabel!),
      ],
      footerNote: 'Generated by Landlord HQ',
    );
  }

  Future<void> downloadRentDuePdf(TransactionModel data) {
    return ReceiptPdfGenerator.generateAndShare(
      documentTitle: 'Rent Invoice - ${data.invoiceNumber}',
      heading: ConstString.amountDue,
      amountLabel: '£${data.amount.toStringAsFixed(0)}',
      rows: [
        MapEntry(ConstString.tenant, data.tenantName),
        MapEntry(ConstString.property, data.propertyName),
        MapEntry(ConstString.unit, data.unitLabel),
        MapEntry(ConstString.type, data.typeLabel),
        MapEntry(ConstString.dueDate, data.dueDateLabel),
        MapEntry(ConstString.invoiceHash, data.invoiceNumber),
      ],
      footerNote: 'Generated by Landlord HQ',
    );
  }
}