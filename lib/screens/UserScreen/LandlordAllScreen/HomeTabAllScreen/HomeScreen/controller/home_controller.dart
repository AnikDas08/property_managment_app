// lib/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/controller/home_controller.dart
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_icons.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../BaseScreen/NotificationScreen/controller/notification_controller.dart';
import '../../../DrawerAllScreen/SmartReminders/controller/smart_reminders_controller.dart';
import '../../../DrawerAllScreen/SmartReminders/model/smart_reminder_model.dart';
import '../../Finance/controller/finance_controller.dart';
import '../../Maintenance/controller/maintenance_controller.dart';
import '../model/home_dashboard_model.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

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

  /// Smart Reminders section: every reminder of the landlord (general and
  /// compliance), not tied to one property.
  /// GET /utils-reminders/my-reminders
  Future<void> fetchMyReminders() async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.utilsMyReminders,
      );
      if (response == null || response['success'] != true) return;

      final data = response['data'];
      List<dynamic> list = const [];
      if (data is List) {
        list = data;
      } else if (data is Map) {
        for (final key in const ['reminders', 'items', 'data', 'result']) {
          if (data[key] is List) {
            list = data[key] as List;
            break;
          }
        }
      }

      reminders.value = list
          .whereType<Map<String, dynamic>>()
          // A compliance reminder switched off (isReminder: false) is hidden.
          .where((m) => m['isReminder'] != false)
          .map((m) {
        final r = SmartReminderModel.fromJson(m);
        // Compliance / appliance / alarm reminders keep their type colour; general ones turn
        // red when overdue.
        final isOverdue = !r.hasTypeVisual &&
            r.category == ReminderCategory.overdue;
        final subtitle = [
          if (r.propertyName.isNotEmpty) r.propertyName,
          if (r.daysLateLabel.isNotEmpty) r.daysLateLabel,
        ].join(' · ');
        return ReminderItemModel(
          icon: r.visual.icon,
          iconColor:
              isOverdue ? ConstColor.errorColor : r.visual.iconColor,
          iconBg: isOverdue ? ConstColor.errorBg : r.visual.bgColor,
          title: r.title,
          subtitle: subtitle,
          id: r.id,
          reminder: r,
        );
      }).toList();
    } catch (e) {
      errorLog("fetchMyReminders", e);
    }
  }

  void refreshUnreadCount() => NotificationController.refreshBadge();

  void onAttentionItemTap(AttentionItemModel item) {
    switch (item.kind) {
      case AttentionItemKind.overdueRent:
        final finance = Get.isRegistered<FinanceController>()
            ? Get.find<FinanceController>()
            : Get.put(FinanceController());
        finance.openRecordPaymentStep1();
        break;
      case AttentionItemKind.tenantReports:
        final maintenance = Get.isRegistered<MaintenanceController>()
            ? Get.find<MaintenanceController>()
            : Get.put(MaintenanceController());
        maintenance.selectFilterTab(1);
        Get.toNamed(AppRoutes.maintenanceListScreen);
        break;
    }
  }

  Future<void> onReminderTap(ReminderItemModel item) async {
    final id = item.id?.trim() ?? '';
    if (id.isEmpty) return;

    final remindersController = Get.isRegistered<SmartRemindersController>()
        ? Get.find<SmartRemindersController>()
        : Get.put(SmartRemindersController());

    // General reminder → detail page; compliance reminder (gas_safety, ...)
    // → that property's compliance screen (handled in openDetail).
    if (item.reminder != null) {
      await remindersController.openDetail(item.reminder!);
      return;
    }

    final isOverdue = item.iconColor == ConstColor.errorColor;
    await remindersController.openDetail(
      SmartReminderModel(
        id: id,
        title: item.title,
        propertyName: item.subtitle,
        expiryDate: DateTime.now(),
        expiryDateLabel: '',
        daysLateLabel: '',
        category:
            isOverdue ? ReminderCategory.overdue : ReminderCategory.dueSoon,
      ),
    );
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    fetchMyReminders();

    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.landlordDashboard,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          // 1. Unread notifications count
          // Badge comes only from GET /notifications meta.unreadCount —
          // the dashboard's unreadNotificationsCount is not used (it
          // briefly showed a wrong "9+").
          NotificationController.refreshBadge();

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
                  kind: AttentionItemKind.overdueRent,
                  svgPath: ConstIcons.overdueRentIcon,
                  iconColor: ConstColor.errorColor,
                  iconBg: ConstColor.errorBg,
                  title: (overdueRent['title'] ??
                          '${overdueRent['count'] ?? 0} overdue rent')
                      .toString(),
                  subtitle: toGbp((overdueRent['subtitle'] ??
                          '${overdueRent['formattedAmount'] ?? ''} to collect')
                      .toString()),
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
                  kind: AttentionItemKind.tenantReports,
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

          // 5. Smart reminders now come from fetchMyReminders().
        }
      }
    } catch (e) {
      errorLog("fetchDashboard", e);
    } finally {
      isLoading.value = false;
    }
  }
}