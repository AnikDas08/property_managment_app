import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/log_print.dart';

class PrivacyPolicyController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString content = ''.obs;
  final RxBool hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPrivacyPolicy();
  }

  Future<void> fetchPrivacyPolicy() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.rulesAbout,
        queryParameters: {'type': 'privacy'},
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map) {
          content.value = data['content']?.toString() ?? '';
        } else {
          content.value = '';
        }
      } else {
        hasError.value = true;
      }
    } catch (e) {
      errorLog('fetchPrivacyPolicy', e);
      hasError.value = true;
    } finally {
      isLoading.value = false;
      update();
    }
  }
}
