import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Drawer/model/drawer_profile_model.dart';

class TenantDrawerController extends GetxController {
  final Rx<DrawerProfileModel> profile = const DrawerProfileModel(
    name: 'Tenant',
    roleLabel: 'Tenant',
  ).obs;

  String get tenantName => profile.value.name;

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
          final role = data['role']?.toString() ?? 'tenant';
          profile.value = DrawerProfileModel(
            name: data['name']?.toString() ?? 'Tenant',
            roleLabel: role.isEmpty
                ? 'Tenant'
                : '${role[0].toUpperCase()}${role.substring(1)}',
            avatarUrl: avatar,
          );
        }
      }
    } catch (e) {
      errorLog('TenantDrawerController.fetchProfile', e);
    }
  }

  void onContractorsTap() {
    Get.toNamed(AppRoutes.tenantContractorListScreen);
  }

  void onEmergencyContactTap() {
    Get.toNamed(AppRoutes.tenantEmergencyContactScreen);
  }

  void onLogOutTap() {
    ConfirmActionDialog.show(
      title: 'Log out',
      message: 'Are you sure you want to log out of your account?',
      confirmLabel: 'Log out',
      onConfirm: () async {
        await StorageServices.instance.logout();
        Get.offAllNamed(AppRoutes.onboardingScreen);
      },
    );
  }
}
