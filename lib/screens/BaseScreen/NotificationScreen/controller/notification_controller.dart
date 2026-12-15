import 'package:get/get.dart';
import '../../../../constant/app_api_url.dart';
import '../../../../constant/const_string.dart';
import '../../../../routes/app_routes/app_routes.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/storage/storage_services.dart';
import '../../../../utils/log_print.dart';
import '../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../UserScreen/ContrutorAllScreen/ContrutorHomeTapScreen/ContractorHomeTap/controller/contractorHomeTapController.dart';
import '../../../UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/controller/home_controller.dart';
import '../../../UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/controller/smart_reminders_controller.dart';
import '../../../UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantMainHomeScreen/controller/tenantMainHomeController.dart';
import '../model/notification_model.dart';

class NotificationController extends GetxController {
  final selectedTabIndex = 0.obs; // 0 = All, 1 = Unread
  final RxList<NotificationGroupModel> groups = <NotificationGroupModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMarkingAll = false.obs;
  final RxInt metaUnreadCount = 0.obs;

  List<NotificationGroupModel> get filteredGroups {
    if (selectedTabIndex.value == 0) return groups;
    return groups
        .map(
          (g) => NotificationGroupModel(
            sectionLabel: g.sectionLabel,
            items: g.items.where((i) => i.isUnread).toList(),
          ),
        )
        .where((g) => g.items.isNotEmpty)
        .toList();
  }

  int get unreadCount {
    final local = groups.fold(
      0,
      (sum, g) => sum + g.items.where((i) => i.isUnread).length,
    );
    return local;
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  void selectTab(int index) => selectedTabIndex.value = index;

  /// True only when the controller already exists. `Get.isRegistered` is
  /// also true for a lazyPut that was never built, and `Get.find` would then
  /// create it — e.g. the landlord HomeController (dashboard + reminders
  /// APIs) inside the tenant app.
  static bool _isAlive<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  void _syncHomeBadge() {
    if (_isAlive<HomeController>()) {
      Get.find<HomeController>().unreadNotificationCount.value = unreadCount;
    }
    if (_isAlive<TenantMainHomeController>()) {
      Get.find<TenantMainHomeController>().unreadNotificationsCount.value = unreadCount;
    }
    if (_isAlive<ContractorHomeTapController>()) {
      Get.find<ContractorHomeTapController>().unreadNotificationsCount.value = unreadCount;
    }
    metaUnreadCount.value = unreadCount;
  }

  void _markLocalAllRead() {
    groups.value = groups
        .map(
          (g) => NotificationGroupModel(
            sectionLabel: g.sectionLabel,
            items: g.items.map((i) => i.copyWith(isUnread: false)).toList(),
          ),
        )
        .toList();
    _syncHomeBadge();
  }

  void _markLocalItemRead(String id) {
    groups.value = groups
        .map(
          (g) => NotificationGroupModel(
            sectionLabel: g.sectionLabel,
            items: g.items
                .map(
                  (i) => i.id == id ? i.copyWith(isUnread: false) : i,
                )
                .toList(),
          ),
        )
        .toList();
    _syncHomeBadge();
  }

  Future<void> markAllAsRead() async {
    if (isMarkingAll.value) return;
    if (unreadCount == 0) return;

    isMarkingAll.value = true;
    try {
      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.notifications,
      );
      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        _markLocalAllRead();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to mark all as read');
      }
    } catch (e) {
      errorLog('markAllAsRead', e);
      AppSnackBar.error('Failed to mark all as read');
    } finally {
      isMarkingAll.value = false;
    }
  }

  Future<void> markOneAsRead(NotificationItemModel item) async {
    if (item.id.isEmpty) return;

    if (item.isUnread) {
      _markLocalItemRead(item.id);

      try {
        final response = await ApiServices.instance.patchServices(
          url: AppApiUrl.instance.notificationRead(item.id),
        );
        if (response == null ||
            (response['success'] != true &&
                response['statusCode'] != 200 &&
                response['statusCode'] != 201)) {
          await fetchNotifications();
          if (response != null && response['message'] != null) {
            AppSnackBar.error(response['message'].toString());
          }
        }
      } catch (e) {
        errorLog('markOneAsRead', e);
        await fetchNotifications();
      }
    }

    _handleNavigation(item);
  }

  void _handleNavigation(NotificationItemModel item) {
    final refModel = (item.referenceModel ?? '').toLowerCase();
    final type = (item.type ?? '').toLowerCase();
    final refId = item.referenceId ?? '';
    final role = StorageServices.myRole.toLowerCase();

    if (refModel == 'maintenance' || type.contains('job') || type.contains('maintenance') || type.contains('issue')) {
      if (refId.isNotEmpty) {
        if (role == 'contractor') {
          Get.toNamed(AppRoutes.contractorJobDetailsScreen, arguments: refId);
        } else if (role == 'tenant') {
          Get.toNamed(AppRoutes.tenantMaintenanceIssueScreen, arguments: refId);
        } else {
          Get.toNamed(AppRoutes.maintenanceIssueDetailScreen, arguments: refId);
        }
      } else {
        if (role == 'contractor') {
          Get.toNamed(AppRoutes.contractorJobTapScreen);
        } else if (role == 'tenant') {
          Get.toNamed(AppRoutes.tenantMaintenanceTapScreen);
        } else {
          Get.toNamed(AppRoutes.maintenanceListScreen);
        }
      }
    } else if (type.contains('announcement')) {
      if (refId.isNotEmpty) {
        Get.toNamed(AppRoutes.tenantAnnouncementDetailsScreen, arguments: refId);
      } else {
        Get.toNamed(AppRoutes.tenantAnnouncementsScreen);
      }
    } else if (type.contains('reminder') || refModel.contains('smartreminder')) {
      if (_isAlive<SmartRemindersController>()) {
        Get.find<SmartRemindersController>().openGeneral();
      }
      Get.toNamed(AppRoutes.smartRemindersScreen);
    } else if (type.contains('invitation') || type.contains('invite')) {
      if (role == 'contractor') {
        Get.toNamed(AppRoutes.contractorHomeTapScreen);
      } else if (role == 'tenant') {
        Get.toNamed(AppRoutes.tenantActiveTenancyScreen);
      } else {
        Get.toNamed(AppRoutes.tenantsDirectoryScreen);
      }
    }
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.notifications,
      );
      if (response != null && response['success'] == true) {
        List<dynamic> list = [];
        final rawData = response['data'];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map) {
          list = (rawData['notifications'] ?? rawData['data'] ?? rawData['items']) as List? ?? [];
        }

        final items = list
            .whereType<Map<String, dynamic>>()
            .map(NotificationItemModel.fromJson)
            .where((n) => n.id.isNotEmpty || n.title.isNotEmpty)
            .toList();

        items.sort((a, b) {
          final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });

        groups.value = _groupItems(items);

        final meta = response['meta'];
        if (meta is Map) {
          metaUnreadCount.value =
              (meta['unreadCount'] as num?)?.toInt() ??
              items.where((i) => i.isUnread).length;
        } else {
          metaUnreadCount.value = items.where((i) => i.isUnread).length;
        }
        _syncHomeBadge();
      }
    } catch (e) {
      errorLog('fetchNotifications', e);
    } finally {
      isLoading.value = false;
    }
  }

  List<NotificationGroupModel> _groupItems(List<NotificationItemModel> items) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    final today = <NotificationItemModel>[];
    final earlier = <NotificationItemModel>[];

    for (final item in items) {
      final created = item.createdAt;
      if (created != null && !created.isBefore(todayStart)) {
        today.add(item);
      } else {
        earlier.add(item);
      }
    }

    return [
      if (today.isNotEmpty)
        NotificationGroupModel(
          sectionLabel: ConstString.today,
          items: today,
        ),
      if (earlier.isNotEmpty)
        NotificationGroupModel(
          sectionLabel: ConstString.earlier,
          items: earlier,
        ),
    ];
  }
}