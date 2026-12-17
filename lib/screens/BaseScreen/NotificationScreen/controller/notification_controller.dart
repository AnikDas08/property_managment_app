import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../constant/app_api_url.dart';
import '../../../../constant/const_string.dart';
import '../../../../routes/app_routes/app_routes.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/storage/storage_services.dart';
import '../../../../utils/log_print.dart';
import '../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../widget/app_snack_bar/in_app_notification_banner.dart';
import '../../../UserScreen/ContrutorAllScreen/ContrutorHomeTapScreen/ContractorHomeTap/controller/contractorHomeTapController.dart';
import '../../../UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/controller/home_controller.dart';
import '../../../UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/controller/smart_reminders_controller.dart';
import '../../../UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantMainHomeScreen/controller/tenantMainHomeController.dart';
import '../../MessagesScreen/ChatDetailScreen/Controller/chat_detail_screen_controller.dart';
import '../../NavBar/controller/navbar_controller.dart';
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

  /// `send-notification::<userId>` from the socket. If the notification
  /// screen is open, reload it (which also syncs the badge); otherwise bump
  /// the home badge of whichever role is active.
  static void onSocketNotification(dynamic data) {
    _showBanner(data);
    // A chat message is not a notification: banner only, no badge bump and
    // no notification-list reload (chat unread lives in the Messages tab).
    if (data is Map && _isMessageNotification(data)) return;
    if (_isAlive<NotificationController>()) {
      Get.find<NotificationController>().fetchNotifications();
    } else {
      refreshBadge();
    }
  }

  /// Badge = `meta.unreadCount` of GET /notifications (the server's total,
  /// not just the first page). Light call: one item is enough for meta.
  static Future<void> refreshBadge() async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.notifications,
        queryParameters: {'page': 1, 'limit': 1},
      );
      if (response == null || response['success'] != true) return;
      final count = _serverUnread(response);
      if (count != null) _applyBadge(count);
    } catch (e) {
      errorLog('refreshBadge', e);
    }
  }

  static int? _serverUnread(dynamic response) {
    final meta = response is Map ? response['meta'] : null;
    final value = meta is Map ? meta['unreadCount'] : null;
    return value is num ? value.toInt() : null;
  }

  /// Sets the bell badge on every live home screen and on this screen.
  static void _applyBadge(int count) {
    final value = count < 0 ? 0 : count;
    if (_isAlive<HomeController>()) {
      Get.find<HomeController>().unreadNotificationCount.value = value;
    }
    if (_isAlive<TenantMainHomeController>()) {
      Get.find<TenantMainHomeController>().unreadNotificationsCount.value = value;
    }
    if (_isAlive<ContractorHomeTapController>()) {
      Get.find<ContractorHomeTapController>().unreadNotificationsCount.value = value;
    }
    if (_isAlive<NotificationController>()) {
      Get.find<NotificationController>().metaUnreadCount.value = value;
    }
  }

  /// Top banner for `{title, text, ...}`. Not shown on the notification
  /// screen itself — the list refreshes there instead. A chat message gets a
  /// message icon and is not shown while the user is in Messages (list or
  /// a chat), where it already appears in real time.
  static void _showBanner(dynamic data) {
    if (Get.currentRoute == AppRoutes.notificationScreen) return;
    final map = data is Map ? data : const {};
    final isMessage = _isMessageNotification(map);
    if (isMessage && _isInMessages()) return;

    final title = (map['title'] ?? '').toString();
    final body = (map['text'] ?? map['message'] ?? map['body'] ?? '').toString();
    InAppNotificationBanner.show(
      title: title,
      body: body,
      icon: isMessage
          ? Icons.chat_bubble_outline_rounded
          : Icons.notifications_active_outlined,
      onTap: isMessage ? _openMessagesTab : _openNotificationScreen,
    );
  }

  static bool _isMessageNotification(Map map) {
    final type = (map['type'] ?? '').toString().toLowerCase();
    final refModel = (map['referenceModel'] ?? '').toString().toLowerCase();
    return type.contains('message') ||
        type.contains('chat') ||
        refModel.contains('message') ||
        refModel.contains('chat');
  }

  /// In a chat, or on the Messages tab of the bottom bar. The chat check
  /// also uses the controller, because the route name alone is not reliable
  /// (e.g. while another overlay is open on top of the chat).
  static bool _isInMessages() {
    if (Get.currentRoute == AppRoutes.chatDetailScreen ||
        Get.isRegistered<ChatDetailScreenController>()) {
      return true;
    }
    if (Get.isRegistered<NavbarController>()) {
      final nav = Get.find<NavbarController>();
      final i = nav.selectedIndex.value;
      final onMessagesTab = i < nav.labels.length && nav.labels[i] == 'Messages';
      // Not tied to Get.currentRoute (unreliable here); the only screen
      // opened from the Messages tab is a chat, covered above.
      if (onMessagesTab) return true;
    }
    return false;
  }

  static void _openNotificationScreen() {
    if (Get.currentRoute != AppRoutes.notificationScreen) {
      Get.toNamed(AppRoutes.notificationScreen);
    }
  }

  static void _openMessagesTab() {
    if (!Get.isRegistered<NavbarController>()) return;
    final nav = Get.find<NavbarController>();
    final i = nav.labels.indexOf('Messages');
    if (i < 0) return;
    Get.until((route) => route.settings.name == AppRoutes.navBar);
    nav.onTapValueChange(i);
  }

  /// Pushes [metaUnreadCount] (the server's unread total) to the badges.
  void _syncHomeBadge() => _applyBadge(metaUnreadCount.value);

  void _markLocalAllRead() {
    groups.value = groups
        .map(
          (g) => NotificationGroupModel(
            sectionLabel: g.sectionLabel,
            items: g.items.map((i) => i.copyWith(isUnread: false)).toList(),
          ),
        )
        .toList();
    metaUnreadCount.value = 0;
    _syncHomeBadge();
  }

  void _markLocalItemRead(String id) {
    final wasUnread = groups.any(
      (g) => g.items.any((i) => i.id == id && i.isUnread),
    );
    if (wasUnread && metaUnreadCount.value > 0) metaUnreadCount.value--;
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
    if (metaUnreadCount.value == 0 && unreadCount == 0) return;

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

        metaUnreadCount.value = _serverUnread(response) ??
            items.where((i) => i.isUnread).length;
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