import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../utils/phone_dialer.dart';

class ContractorEmergencyContactController extends GetxController {
  final RxString landlordName = 'Landlord'.obs;
  final RxString landlordPhone = ''.obs;
  final RxString landlordProfileImage = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEmergencyContact();
  }

  Future<void> fetchEmergencyContact() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantMyTenancy,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic> && data['landlord'] is Map<String, dynamic>) {
          final landlord = data['landlord'] as Map<String, dynamic>;
          landlordName.value = landlord['name']?.toString() ?? 'Landlord';
          final pImg = landlord['profileImage']?.toString();
          if (pImg != null && pImg.isNotEmpty && !pImg.toLowerCase().contains('null')) {
            landlordProfileImage.value = AppApiUrl.resolveImageUrl(pImg);
          }
          final eContact = landlord['emergencyContact']?.toString() ??
              landlord['emergencyPhone']?.toString() ??
              landlord['phone']?.toString() ??
              '';
          landlordPhone.value = eContact;
        }
      }
    } catch (e) {
      errorLog('ContractorEmergencyContactController.fetchEmergencyContact', e);
    } finally {
      isLoading.value = false;
    }
  }

  void onCallTap() {
    openPhoneDialer(landlordPhone.value);
  }
}