import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class EarningsSummary {
  final double totalEarnings;
  final String formattedTotalEarnings;
  final double thisMonthEarnings;
  final String formattedThisMonthEarnings;
  final double pendingPayouts;
  final String formattedPendingPayouts;
  final int totalPaidJobs;
  final String currencySymbol;

  const EarningsSummary({
    this.totalEarnings = 0.0,
    this.formattedTotalEarnings = "£0",
    this.thisMonthEarnings = 0.0,
    this.formattedThisMonthEarnings = "£0",
    this.pendingPayouts = 0.0,
    this.formattedPendingPayouts = "£0",
    this.totalPaidJobs = 0,
    this.currencySymbol = "£",
  });
}

class EarningItem {
  final String id;
  final String jobId;
  final String title;
  final String date;
  final String amount;
  final String propertyName;
  final String? landlordName;
  final String paymentStatus;

  EarningItem({
    required this.id,
    required this.jobId,
    required this.title,
    required this.date,
    required this.amount,
    required this.propertyName,
    this.landlordName,
    required this.paymentStatus,
  });
}

class EarningsPayoutsController extends GetxController {
  final RxBool isLoading = false.obs;
  final Rx<EarningsSummary> summary = const EarningsSummary().obs;
  final RxList<EarningItem> earnings = <EarningItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchEarningsHistory();
  }

  Future<void> fetchEarningsHistory() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorEarnings,
      );

      appLog("Contractor Earnings Response: $response");

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data is Map<String, dynamic>) {
          // Summary Parsing
          if (data['summary'] != null && data['summary'] is Map<String, dynamic>) {
            final sMap = data['summary'] as Map<String, dynamic>;
            final symbol = toGbp(sMap['currencySymbol']?.toString() ?? kGbp);

            final double tot = double.tryParse(sMap['totalEarnings']?.toString() ?? '0') ?? 0.0;
            final String fmtTot = toGbp(sMap['formattedTotalEarnings']?.toString() ?? '$symbol$tot');

            final double thisMonth = double.tryParse(sMap['thisMonthEarnings']?.toString() ?? '0') ?? 0.0;
            final String fmtMonth = toGbp(sMap['formattedThisMonthEarnings']?.toString() ?? '$symbol$thisMonth');

            final double pending = double.tryParse(sMap['pendingPayouts']?.toString() ?? '0') ?? 0.0;
            final String fmtPending = toGbp(sMap['formattedPendingPayouts']?.toString() ?? '$symbol$pending');

            final int paidJobs = int.tryParse(sMap['totalPaidJobs']?.toString() ?? '0') ?? 0;

            summary.value = EarningsSummary(
              totalEarnings: tot,
              formattedTotalEarnings: fmtTot,
              thisMonthEarnings: thisMonth,
              formattedThisMonthEarnings: fmtMonth,
              pendingPayouts: pending,
              formattedPendingPayouts: fmtPending,
              totalPaidJobs: paidJobs,
              currencySymbol: symbol,
            );
          }

          // Transactions Parsing
          if (data['transactions'] != null && data['transactions'] is List) {
            final List<dynamic> list = data['transactions'];
            earnings.value = list.map((json) {
              final Map<String, dynamic> tMap = json as Map<String, dynamic>;

              final String symbol = toGbp(tMap['currencySymbol']?.toString() ?? summary.value.currencySymbol);
              final String titleStr = tMap['title']?.toString() ?? tMap['issueTitle']?.toString() ?? 'Job Payout';
              final String jId = tMap['jobId']?.toString() ?? '';
              final String dateStr = tMap['dateFormatted']?.toString() ?? _formatDate(tMap['paidAt']?.toString() ?? tMap['date']?.toString());
              final String amtStr = toGbp(tMap['formattedAmount']?.toString() ?? '+$symbol${tMap['amount'] ?? 0}');

              final propObj = tMap['property'] as Map<String, dynamic>?;
              final String propName = propObj?['propertyName']?.toString() ?? '';

              final landlordObj = tMap['landlord'] as Map<String, dynamic>?;
              final String? landlordNameVal = landlordObj?['name']?.toString();

              final String payStatus = tMap['paymentStatus']?.toString() ?? 'paid';

              return EarningItem(
                id: tMap['_id']?.toString() ?? tMap['id']?.toString() ?? '',
                jobId: jId,
                title: titleStr,
                date: dateStr,
                amount: amtStr,
                propertyName: propName,
                landlordName: landlordNameVal,
                paymentStatus: payStatus,
              );
            }).toList();
          }
        }
      }
    } catch (e) {
      errorLog('fetchEarningsHistory error', e);
    } finally {
      isLoading.value = false;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}
