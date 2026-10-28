import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/storage/storage_services.dart';

class TenantDrawerController extends GetxController {
  final RxString tenantName = "John Smith".obs;
  
  void onContractorsTap() {
    Get.toNamed(AppRoutes.tenantContractorListScreen);
  }

  void onEmergencyContactTap() {
    Get.toNamed(AppRoutes.tenantEmergencyContactScreen);
  }

  Future<void> onLogOutTap() async {
    await StorageServices.instance.logout();
    Get.offAllNamed(AppRoutes.onboardingScreen);
  }
}
