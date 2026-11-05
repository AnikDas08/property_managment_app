import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class NotificationSettingItem {
  final String key;
  final String title;
  final RxBool isEnabled;

  NotificationSettingItem({
    required this.key,
    required this.title,
    required bool initialValue,
  }) : isEnabled = initialValue.obs;
}

class NotificationSettingsController extends GetxController {
  final RxList<NotificationSettingItem> settings =
      <NotificationSettingItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPreferences();
  }

  Future<void> fetchPreferences() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.notificationPreferences,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          _applyPreferences(data);
        }
      } else {
        _applyFallbackDefaults();
      }
    } catch (e) {
      errorLog('fetchPreferences', e);
      _applyFallbackDefaults();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void _applyPreferences(Map<String, dynamic> data) {
    final list = <NotificationSettingItem>[];

    if (data['settings'] is List) {
      for (final item in data['settings'] as List) {
        if (item is! Map) continue;
        final key = item['key']?.toString() ?? '';
        final label = item['label']?.toString() ?? key;
        if (key.isEmpty) continue;
        list.add(
          NotificationSettingItem(
            key: key,
            title: label,
            initialValue: item['value'] == true,
          ),
        );
      }
    }

    if (list.isEmpty) {
      final rolePrefs = data['rolePreferences'];
      if (rolePrefs is Map) {
        rolePrefs.forEach((key, value) {
          list.add(
            NotificationSettingItem(
              key: key.toString(),
              title: _labelForKey(key.toString()),
              initialValue: value == true,
            ),
          );
        });
      }
    }

    if (list.isEmpty) {
      _applyFallbackDefaults();
      return;
    }

    settings.assignAll(list);
  }

  void _applyFallbackDefaults() {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        settings.assignAll([
          NotificationSettingItem(
            key: 'rentReminders',
            title: 'Rent reminders',
            initialValue: true,
          ),
          NotificationSettingItem(
            key: 'maintenanceUpdates',
            title: 'Maintenance updates',
            initialValue: true,
          ),
          NotificationSettingItem(
            key: 'complianceAlerts',
            title: 'Compliance alerts',
            initialValue: true,
          ),
        ]);
        break;
      case AppUserType.tenant:
        settings.assignAll([
          NotificationSettingItem(
            key: 'maintenanceUpdates',
            title: 'Maintenance updates',
            initialValue: true,
          ),
          NotificationSettingItem(
            key: 'newMessages',
            title: 'New messages',
            initialValue: false,
          ),
          NotificationSettingItem(
            key: 'rentReminders',
            title: 'Rent reminders',
            initialValue: true,
          ),
        ]);
        break;
      case AppUserType.contractor:
        settings.assignAll([
          NotificationSettingItem(
            key: 'jobUpdates',
            title: 'Job updates',
            initialValue: true,
          ),
          NotificationSettingItem(
            key: 'newMessages',
            title: 'New messages',
            initialValue: true,
          ),
        ]);
        break;
    }
  }

  String _labelForKey(String key) {
    switch (key) {
      case 'rentReminders':
        return 'Rent reminders';
      case 'maintenanceUpdates':
        return 'Maintenance updates';
      case 'complianceAlerts':
        return 'Compliance alerts';
      case 'newMessages':
        return 'New messages';
      case 'jobUpdates':
        return 'Job updates';
      default:
        return key
            .replaceAllMapped(
              RegExp(r'([A-Z])'),
              (m) => ' ${m.group(1)}',
            )
            .trim()
            .replaceFirstMapped(
              RegExp(r'^.'),
              (m) => m.group(0)!.toUpperCase(),
            );
    }
  }

  Future<void> toggleSetting(int index, bool value) async {
    if (index < 0 || index >= settings.length) return;
    if (isUpdating.value) return;

    final item = settings[index];
    final previous = item.isEnabled.value;
    item.isEnabled.value = value;

    isUpdating.value = true;
    try {
      final body = <String, dynamic>{
        for (final s in settings) s.key: s.isEnabled.value,
      };

      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.notificationPreferences,
        body: body,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          _applyPreferences(data);
        }
      } else {
        item.isEnabled.value = previous;
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to update preference',
        );
      }
    } catch (e) {
      item.isEnabled.value = previous;
      errorLog('toggleSetting', e);
      AppSnackBar.error('Failed to update preference');
    } finally {
      isUpdating.value = false;
      update();
    }
  }
}
