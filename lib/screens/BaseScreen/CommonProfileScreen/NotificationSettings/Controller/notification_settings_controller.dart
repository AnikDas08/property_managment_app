import 'package:get/get.dart';
import '../../../../../utils/app_role.dart';

class NotificationSettingItem {
  final String title;
  final RxBool isEnabled;

  NotificationSettingItem({required this.title, required bool initialValue})
      : isEnabled = initialValue.obs;
}

class NotificationSettingsController extends GetxController {
  final List<NotificationSettingItem> settings = <NotificationSettingItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        settings.addAll([
          NotificationSettingItem(title: "Rent reminders", initialValue: true),
          NotificationSettingItem(title: "Maintenance updates", initialValue: true),
          NotificationSettingItem(title: "Compliance alerts", initialValue: true),
        ]);
        break;
      case AppUserType.tenant:
        settings.addAll([
          NotificationSettingItem(title: "Maintenance updates", initialValue: true),
          NotificationSettingItem(title: "New messages", initialValue: false),
          NotificationSettingItem(title: "Rent reminders", initialValue: true),
        ]);
        break;
      case AppUserType.contractor:
        settings.addAll([
          NotificationSettingItem(title: "Job updates", initialValue: true),
          NotificationSettingItem(title: "New messages", initialValue: true),
        ]);
        break;
    }
  }

  void toggleSetting(int index, bool value) {
    settings[index].isEnabled.value = value;
  }
}
