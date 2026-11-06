import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class TenantHouserRulesController extends GetxController {
  final isLoading = false.obs;
  final RxString propertyId = ''.obs;
  final RxString houseRulesRaw = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      propertyId.value = Get.arguments.toString();
    }
    if (propertyId.value.isNotEmpty) {
      fetchHouseRules(propertyId.value);
    } else {
      houseRulesRaw.value = 'Rules of here: * there is nothing in this section * you need to do this * explain this well * there is not problem';
    }
  }

  Future<void> fetchHouseRules(String id) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.propertyHouseRules(id),
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        String rulesText = '';
        if (data is Map) {
          rulesText = data['houseRules']?.toString() ?? data['rules']?.toString() ?? '';
        } else if (data is String) {
          rulesText = data;
        }

        houseRulesRaw.value = rulesText;
      }
    } catch (e) {
      errorLog("fetchHouseRules", e);
    } finally {
      isLoading.value = false;
    }
  }
}
