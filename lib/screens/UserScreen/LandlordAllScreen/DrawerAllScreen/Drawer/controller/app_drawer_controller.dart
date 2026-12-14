// lib/screens/UserScreen/LandlordAllScreen/Drawer/controller/app_drawer_controller.dart
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../model/drawer_profile_model.dart';
import '../../SmartReminders/controller/smart_reminders_controller.dart';

class AppDrawerController extends GetxController {
  final Rx<DrawerProfileModel> profile = const DrawerProfileModel(
    name: 'Landlord',
    roleLabel: 'Landlord',
  ).obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.userProfileInfo,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          String? avatar = data['profileImage']?.toString();
          if (avatar != null &&
              (avatar.isEmpty || avatar.toLowerCase().contains('null'))) {
            avatar = null;
          }
          final role = data['role']?.toString() ?? 'landlord';
          profile.value = DrawerProfileModel(
            name: data['name']?.toString() ?? 'Landlord',
            roleLabel: role.isEmpty
                ? 'Landlord'
                : '${role[0].toUpperCase()}${role.substring(1)}',
            avatarUrl: avatar,
          );
        }
      }
    } catch (e) {
      errorLog('AppDrawerController.fetchProfile', e);
    }
  }

  void openSmartReminders() {
    Get.back();
    if (Get.isRegistered<SmartRemindersController>()) {
      Get.find<SmartRemindersController>()
          .applyInitialPropertyFilter(null, scoped: false);
    }
    Get.toNamed(AppRoutes.smartRemindersScreen);
  }

  void openTenants() {
    Get.back();
    Get.toNamed(AppRoutes.tenantsDirectoryScreen);
  }

  void openContractors() {
    Get.back();
    Get.toNamed(AppRoutes.contractorsScreen);
  }

  void openHelpFaq() {
    Get.back();
    Get.toNamed(AppRoutes.helpSupportScreen);
  }

  void logout() {
    Get.back();
    ConfirmActionDialog.show(
      title: 'Log out',
      message: 'Are you sure you want to log out of your account?',
      confirmLabel: 'Log out',
      onConfirm: () async {
        await StorageServices.instance.logout();
        Get.offAllNamed(AppRoutes.roleSelectScreen);
      },
    );
  }
}
