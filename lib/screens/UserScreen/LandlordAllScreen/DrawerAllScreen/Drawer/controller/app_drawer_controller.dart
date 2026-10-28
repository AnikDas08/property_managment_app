// lib/screens/UserScreen/LandlordAllScreen/Drawer/controller/app_drawer_controller.dart
import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../model/drawer_profile_model.dart';

class AppDrawerController extends GetxController {
  final Rx<DrawerProfileModel> profile = const DrawerProfileModel(name: 'John Smith', roleLabel: 'Landlord').obs;

  // TODO: Replace with Dio API call once backend endpoint is ready.
  void openSmartReminders() {
    Get.back();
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

  Future<void> logout() async {
    Get.back();
    await StorageServices.instance.logout();
    Get.offAllNamed(AppRoutes.onboardingScreen);
  }
}