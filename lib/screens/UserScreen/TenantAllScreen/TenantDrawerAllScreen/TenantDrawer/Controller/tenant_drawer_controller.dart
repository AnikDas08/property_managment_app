import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';

class TenantDrawerController extends GetxController {
  final RxString tenantName = "John Smith".obs;
  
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
