import 'package:get/get.dart';
import '../../../../routes/app_routes/app_routes.dart';
import '../../../../service/SocketService/socket_service.dart';
import '../../../../service/storage/storage_services.dart';

class SplashScreenController extends GetxController {

  RxDouble animation = 0.0.obs;

  Future<void> onAppInitialDataLoad() async {
    try {
      animation.value = 0;
      await Future.delayed(const Duration(milliseconds: 500));
      animation.value = 1;

      await Future.delayed(const Duration(seconds: 3));

      await StorageServices.getAllPrefData();
      final token = StorageServices.token.isNotEmpty
          ? StorageServices.token
          : await StorageServices.instance.getToken();

      if (token.isNotEmpty) {
        SocketService.connect();
        Get.offAllNamed(AppRoutes.navBar);
      } else if (await StorageServices.instance.getAppFirstTime()) {
        // First launch after install: show onboarding once.
        Get.offAllNamed(AppRoutes.onboardingScreen);
      } else {
        Get.offAllNamed(AppRoutes.roleSelectScreen);
      }
    } catch (e) {
      Get.offAllNamed(AppRoutes.onboardingScreen);
    }
  }

  @override
  void onInit() {
    super.onInit();
    onAppInitialDataLoad();
  }
}