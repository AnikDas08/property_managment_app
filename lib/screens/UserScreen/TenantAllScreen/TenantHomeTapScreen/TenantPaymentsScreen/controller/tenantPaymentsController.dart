import 'dart:async';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_links/app_links.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class TenantPaymentRecordModel {
  final String id;
  final String title;
  final String subtitle;
  final String dateAndCategory;
  final String amount;
  final String status;
  final bool isPaid;
  final String statusLabel;

  const TenantPaymentRecordModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.dateAndCategory,
    required this.amount,
    required this.status,
    required this.isPaid,
    required this.statusLabel,
  });

  factory TenantPaymentRecordModel.fromJson(Map<String, dynamic> json, String currencySymbol) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final title = json['title']?.toString() ?? json['description']?.toString() ?? 'Payment';

    // Subtitle: Flat · Property · Period
    String unitName = '';
    String propertyName = '';
    if (json['flat'] is Map) {
      unitName = json['flat']['unitName']?.toString() ?? '';
    }
    if (json['property'] is Map) {
      propertyName = json['property']['propertyName']?.toString() ?? '';
    }
    final period = json['formattedPeriodMonth']?.toString() ?? json['periodMonth']?.toString() ?? '';

    final subtitleParts = <String>[];
    if (unitName.isNotEmpty) subtitleParts.add(unitName);
    if (propertyName.isNotEmpty) subtitleParts.add(propertyName);
    if (period.isNotEmpty) subtitleParts.add(period);
    final subtitle = subtitleParts.join(' · ');

    // Date & Category
    final dueDateRaw = json['dueDate']?.toString();
    final dateStr = _formatDate(dueDateRaw);
    final category = json['billCategory']?.toString() ?? json['billType']?.toString() ?? 'Bill';
    final dateAndCategory = dateStr.isNotEmpty ? '$dateStr · $category' : category;

    // Amount
    final amountNum = (json['amount'] as num?)?.toDouble() ?? 0.0;
    final amountStr = '$currencySymbol${amountNum.toStringAsFixed(amountNum.truncateToDouble() == amountNum ? 0 : 2)}';

    // Status
    final status = json['status']?.toString().toLowerCase() ?? '';
    final statusLabel = json['statusLabel']?.toString() ?? (status == 'paid' ? 'Paid' : 'Overdue');
    final isPaid = status == 'paid' || status == 'settled';

    return TenantPaymentRecordModel(
      id: id,
      title: title,
      subtitle: subtitle,
      dateAndCategory: dateAndCategory,
      amount: amountStr,
      status: statusLabel,
      isPaid: isPaid,
      statusLabel: statusLabel,
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class TenantPaymentsController extends GetxController {
  final isLoading = false.obs;
  final RxInt selectedTab = 0.obs; // 0: Rent, 1: Extra charges, 2: Maintenance

  final RxString rentBalance = '£0'.obs;
  final RxString billOutstandingLabel = 'Settled'.obs;
  final RxString nextPaymentDueDate = ''.obs;
  final RxString nextRentDueId = ''.obs;
  final RxBool hasOutstanding = false.obs;
  final RxString currencySymbol = kGbp.obs;

  final RxList<TenantPaymentRecordModel> records = <TenantPaymentRecordModel>[].obs;
  
  StreamSubscription<Uri>? _appLinksSubscription;
  final _appLinks = AppLinks();

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinksSubscription = _appLinks.uriLinkStream.listen((uri) {
      // e.g. imusa04://payment-success or imusa04://payment-cancel
      if (uri.scheme == 'imusa04') {
        if (uri.host == 'payment-success') {
          Get.snackbar('Success', 'Payment completed successfully.');
          fetchTransactions(); // Refresh the list
        } else if (uri.host == 'payment-cancel') {
          Get.snackbar('Cancelled', 'Payment was cancelled.');
        }
      }
    }, onError: (err) {
      errorLog('DeepLinkError', err);
    });
  }

  @override
  void onClose() {
    _appLinksSubscription?.cancel();
    super.onClose();
  }

  String get currentTabQuery {
    switch (selectedTab.value) {
      case 0:
        return 'rent';
      case 1:
        return 'extra-charge';
      case 2:
        return 'maintenance';
      default:
        return 'rent';
    }
  }

  Future<void> fetchTransactions() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantTransactions,
        queryParameters: {'tab': currentTabQuery},
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          // Summary
          final summary = data['summary'] as Map<String, dynamic>?;
          String symbol = kGbp;
          if (summary != null) {
            symbol = toGbp(summary['currencySymbol']?.toString() ?? kGbp);
            currencySymbol.value = symbol;

            final totalDue = (summary['totalDue'] as num?)?.toDouble() ?? 0.0;
            final outstandingCount = (summary['outstandingCount'] as num?)?.toInt() ?? 0;

            rentBalance.value =
                '$symbol${totalDue.toStringAsFixed(totalDue.truncateToDouble() == totalDue ? 0 : 2)}';

            if (outstandingCount > 0) {
              hasOutstanding.value = true;
              billOutstandingLabel.value =
                  '$outstandingCount Bill${outstandingCount == 1 ? '' : 's'} Outstanding';
            } else {
              hasOutstanding.value = false;
              billOutstandingLabel.value = 'Settled';
            }

            final nextRentDue = summary['nextRentDue'] as Map<String, dynamic>?;
            if (nextRentDue != null) {
              final period = nextRentDue['periodMonth']?.toString() ?? '';
              final dueDate = nextRentDue['dueDate']?.toString();
              nextPaymentDueDate.value =
                  period.isNotEmpty ? period : TenantPaymentRecordModel._formatDate(dueDate);
              nextRentDueId.value = nextRentDue['_id']?.toString() ?? nextRentDue['id']?.toString() ?? '';
            } else {
              nextPaymentDueDate.value = 'All payments up to date';
              nextRentDueId.value = '';
            }
          }

          // History records
          final historyList = data['history'] as List<dynamic>?;
          if (historyList != null) {
            records.value = historyList
                .map((e) => TenantPaymentRecordModel.fromJson(e as Map<String, dynamic>, symbol))
                .toList();
          } else {
            records.clear();
          }
        }
      }
    } catch (e) {
      errorLog("fetchTransactions", e);
    } finally {
      isLoading.value = false;
    }
  }

  void onTabChanged(int index) {
    selectedTab.value = index;
    fetchTransactions();
  }

  Future<void> _processPayment(String billId) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.tenantPayStripe(billId),
        body: {},
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data['paymentUrl'] != null) {
          final paymentUrl = data['paymentUrl'].toString();
          final uri = Uri.parse(paymentUrl);
          
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            Get.snackbar('Error', 'Could not launch payment URL.');
          }
        } else {
          Get.snackbar('Error', 'Payment URL not found in response.');
        }
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to initiate payment.');
      }
    } catch (e) {
      errorLog("processPayment", e);
      Get.snackbar('Error', 'An error occurred while initiating payment.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onPayNow() async {
    String billIdToPay = nextRentDueId.value;
    
    // If nextRentDueId is empty, fallback to the first unpaid record in the history list across the active tab
    if (billIdToPay.isEmpty) {
      final firstUnpaidRecord = records.firstWhereOrNull((record) => !record.isPaid);
      if (firstUnpaidRecord != null) {
        billIdToPay = firstUnpaidRecord.id;
      }
    }

    if (billIdToPay.isEmpty) {
      Get.snackbar('Error', 'No outstanding bill found to pay.');
      return;
    }
    await _processPayment(billIdToPay);
  }

  void onRecordTap(TenantPaymentRecordModel record) {
    if (!record.isPaid && record.id.isNotEmpty) {
      _processPayment(record.id);
    }
  }
}
