import 'package:get/get.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Drawer/model/drawer_profile_model.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../ContrutorHomeTapScreen/ContractorHomeTap/controller/contractorHomeTapController.dart';

class ContractorDrawerController extends GetxController {
  final Rx<DrawerProfileModel> profile = const DrawerProfileModel(
    name: 'Contractor',
    roleLabel: 'Contractor',
  ).obs;

  RxString get contractorName => profile.value.name.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ContractorHomeTapController>()) {
      final homeName = Get.find<ContractorHomeTapController>()
          .contractorName
          .value
          .replaceAll(' 👋', '');
      if (homeName.isNotEmpty && homeName != 'Sarah') {
        profile.value = DrawerProfileModel(
          name: homeName,
          roleLabel: 'Contractor',
          avatarUrl: profile.value.avatarUrl,
        );
      }
    }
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
          final role = data['role']?.toString() ?? 'contractor';
          profile.value = DrawerProfileModel(
            name: data['name']?.toString() ?? 'Contractor',
            roleLabel: role.isEmpty
                ? 'Contractor'
                : '${role[0].toUpperCase()}${role.substring(1)}',
            avatarUrl: avatar,
          );
        }
      }
    } catch (e) {
      errorLog('ContractorDrawerController.fetchProfile', e);
    }
  }

  void onTenantsTap() {
    Get.toNamed(AppRoutes.contractorTenantListScreen);
  }

  void onContractorEmergencyContact() {
    Get.toNamed(AppRoutes.contractorEmergencyContact);
  }

  void openHelpFaq() {
    Get.toNamed(AppRoutes.helpSupportScreen);
  }

  // void onJobsTap() {
  //   if (Get.isRegistered<ContractorHomeTapController>()) {
  //     Get.find<ContractorHomeTapController>().onStatusCardTap('All');
  //   }
  // }

  void onLogOutTap() {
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
