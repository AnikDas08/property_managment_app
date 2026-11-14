import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../utils/phone_dialer.dart';

class ContractorEmergencyContactModel {
  final String landlordId;
  final String name;
  final String email;
  final String phone;
  final String emergencyContact;
  final String? profileImage;
  final String companyName;

  ContractorEmergencyContactModel({
    required this.landlordId,
    required this.name,
    required this.email,
    required this.phone,
    required this.emergencyContact,
    this.profileImage,
    required this.companyName,
  });

  factory ContractorEmergencyContactModel.fromJson(Map<String, dynamic> json) {
    final pImg = json['profileImage']?.toString();
    final profileImage = (pImg != null && pImg.isNotEmpty && !pImg.toLowerCase().contains('null'))
        ? AppApiUrl.resolveImageUrl(pImg)
        : null;

    final eContact = json['emergencyContact']?.toString() ??
        json['emergencyPhone']?.toString() ??
        json['phone']?.toString() ??
        '';

    return ContractorEmergencyContactModel(
      landlordId: json['landlordId']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Landlord',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      emergencyContact: eContact,
      profileImage: profileImage,
      companyName: json['companyName']?.toString() ?? '',
    );
  }
}

class ContractorEmergencyContactController extends GetxController {
  final RxList<ContractorEmergencyContactModel> contacts = <ContractorEmergencyContactModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEmergencyContacts();
  }

  Future<void> fetchEmergencyContacts() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorEmergencyContacts,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is List) {
          contacts.value = data
              .whereType<Map<String, dynamic>>()
              .map(ContractorEmergencyContactModel.fromJson)
              .toList();
        }
      }
    } catch (e) {
      errorLog('ContractorEmergencyContactController.fetchEmergencyContacts', e);
    } finally {
      isLoading.value = false;
    }
  }

  void onCallTap(ContractorEmergencyContactModel contact) {
    final phone = contact.emergencyContact.isNotEmpty
        ? contact.emergencyContact
        : contact.phone;
    openPhoneDialer(phone);
  }
}