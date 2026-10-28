// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/controller/home_controller.dart
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_icons.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../BaseScreen/NotificationScreen/controller/notification_controller.dart';
import '../model/home_dashboard_model.dart';

class HomeController extends GetxController {
  final isLoading = false.obs;
  final RxInt unreadNotificationCount = 0.obs;

  final Rx<IncomeOverviewModel> incomeOverview = const IncomeOverviewModel(
    monthlyIncome: 0,
    occupiedPropertiesCount: 0,
    totalProperties: 0,
    totalTenants: 0,
    occupiedPercentage: 0,
  ).obs;

  final Rx<FinancialOverviewModel> financialOverview = const FinancialOverviewModel(
    collectedPercentage: 0,
    paidAmount: 0,
    pendingAmount: 0,
    overdueAmount: 0,
  ).obs;

  final RxList<AttentionItemModel> attentionItems = <AttentionItemModel>[].obs;
  final RxList<ReminderItemModel> reminders = <ReminderItemModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  void refreshUnreadCount() {
    if (Get.isRegistered<NotificationController>()) {
      unreadNotificationCount.value = Get.find<NotificationController>().unreadCount;
    }
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;

    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.landlordDashboard,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          // 1. Unread notifications count
          unreadNotificationCount.value =
              (data['unreadNotificationsCount'] as num?)?.toInt() ?? 0;

          // 2. Income overview
          if (data['incomeOverview'] != null) {
            incomeOverview.value =
                IncomeOverviewModel.fromJson(data['incomeOverview']);
          }

          // 3. Financial overview
          if (data['financialOverview'] != null) {
            financialOverview.value =
                FinancialOverviewModel.fromJson(data['financialOverview']);
          }

          // 4. Needs attention
          final needsAttention =
              data['needsAttention'] as Map<String, dynamic>?;
          if (needsAttention != null) {
            final List<AttentionItemModel> items = [];
            final overdueRent =
                needsAttention['overdueRent'] as Map<String, dynamic>?;
            if (overdueRent != null &&
                (overdueRent['title'] != null ||
                    (overdueRent['count'] ?? 0) > 0)) {
              items.add(
                AttentionItemModel(
                  svgPath: ConstIcons.overdueRentIcon,
                  iconColor: ConstColor.errorColor,
                  iconBg: ConstColor.errorBg,
                  title: (overdueRent['title'] ??
                          '${overdueRent['count'] ?? 0} overdue rent')
                      .toString(),
                  subtitle: (overdueRent['subtitle'] ??
                          '${overdueRent['formattedAmount'] ?? ''} to collect')
                      .toString(),
                  actionRoute: overdueRent['actionRoute']?.toString(),
                ),
              );
            }

            final tenantReports =
                needsAttention['tenantReports'] as Map<String, dynamic>?;
            if (tenantReports != null &&
                (tenantReports['title'] != null ||
                    (tenantReports['count'] ?? 0) >= 0)) {
              items.add(
                AttentionItemModel(
                  svgPath: ConstIcons.issuesTabIcon,
                  iconColor: ConstColor.contractorIconColor,
                  iconBg: ConstColor.contractorIconBg,
                  title: (tenantReports['title'] ??
                          '${tenantReports['count'] ?? 0} tenant reports need contractor')
                      .toString(),
                  subtitle: (tenantReports['subtitle'] ?? '').toString(),
                  actionRoute: tenantReports['actionRoute']?.toString(),
                ),
              );
            }
            attentionItems.value = items;
          }

          // 5. Smart reminders
          final smartReminders =
              data['smartReminders'] as Map<String, dynamic>?;
          if (smartReminders != null) {
            final reminderList =
                smartReminders['items'] as List<dynamic>? ?? [];
            final List<ReminderItemModel> items = [];
            for (final rem in reminderList) {
              if (rem is Map<String, dynamic>) {
                final isOverdue = rem['isOverdue'] == true ||
                    rem['status'] == 'overdue' ||
                    rem['urgencyLevel'] == 'overdue';
                items.add(
                  ReminderItemModel(
                    svgPath: ConstIcons.gasCertificateExpiryIcon,
                    iconColor: isOverdue
                        ? ConstColor.errorColor
                        : ConstColor.contractorIconColor,
                    iconBg: isOverdue
                        ? ConstColor.errorBg
                        : ConstColor.contractorIconBg,
                    title: (rem['title'] ?? 'Certificate Renewal').toString(),
                    subtitle: (rem['displaySubtitle'] ??
                            '${rem['propertyName'] ?? ''} · ${rem['statusText'] ?? ''}')
                        .toString(),
                    id: rem['id']?.toString(),
                  ),
                );
              }
            }
            reminders.value = items;
          }
        }
      }
    } catch (e) {
      errorLog("fetchDashboard", e);
    } finally {
      isLoading.value = false;
    }
  }
}