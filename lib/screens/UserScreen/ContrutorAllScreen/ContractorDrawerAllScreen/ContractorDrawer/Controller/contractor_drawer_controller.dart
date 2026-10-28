import 'package:get/get.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/storage/storage_services.dart';
import '../../../ContrutorHomeTapScreen/ContractorHomeTap/controller/contractorHomeTapController.dart';

class ContractorDrawerController extends GetxController {
  final RxString contractorName = "Sarah".obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ContractorHomeTapController>()) {
      contractorName.value = Get.find<ContractorHomeTapController>().contractorName.value.replaceAll(' 👋', '');
    }
  }

  void onTenantsTap() {
    Get.toNamed(AppRoutes.contractorTenantListScreen);
  }
  void onContractorEmergencyContact() {
    Get.toNamed(AppRoutes.contractorEmergencyContact);
  }

  void openHelpFaq() {
    Get.back();
    Get.toNamed(AppRoutes.helpSupportScreen);
  }

  // void onJobsTap() {
  //   if (Get.isRegistered<ContractorHomeTapController>()) {
  //     Get.find<ContractorHomeTapController>().onStatusCardTap('All');
  //   }
  // }

  Future<void> onLogOutTap() async {
    await StorageServices.instance.logout();
    Get.offAllNamed(AppRoutes.onboardingScreen);
  }
}
