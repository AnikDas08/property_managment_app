import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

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

  final RxString rentBalance = '\$0'.obs;
  final RxString billOutstandingLabel = 'Settled'.obs;
  final RxString nextPaymentDueDate = ''.obs;
  final RxBool hasOutstanding = false.obs;
  final RxString currencySymbol = '\$'.obs;

  final RxList<TenantPaymentRecordModel> records = <TenantPaymentRecordModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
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
          String symbol = '\$';
          if (summary != null) {
            symbol = summary['currencySymbol']?.toString() ?? '\$';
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
            } else {
              nextPaymentDueDate.value = 'All payments up to date';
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

  void onPayNow() {
    // Payment callback placeholder
  }

  void onRecordTap(TenantPaymentRecordModel record) {
    // Optional record tap
  }
}
