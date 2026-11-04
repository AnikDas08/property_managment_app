// lib/screens/UserScreen/NotificationScreen/controller/notification_controller.dart
import 'package:get/get.dart';
import '../../../../constant/app_api_url.dart';
import '../../../../constant/const_string.dart';
import '../../../../service/api/api_service.dart';
import '../../../../utils/log_print.dart';
import '../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/controller/home_controller.dart';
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

  void _syncHomeBadge() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().unreadNotificationCount.value = unreadCount;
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
    if (!item.isUnread || item.id.isEmpty) return;

    // Optimistic UI
    _markLocalItemRead(item.id);

    try {
      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.notificationRead(item.id),
      );
      if (response == null ||
          (response['success'] != true &&
              response['statusCode'] != 200 &&
              response['statusCode'] != 201)) {
        // Revert by refetching if API failed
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

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.notifications,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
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
