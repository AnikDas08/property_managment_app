import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../utils/log_print.dart';
import '../../TenantContractorList/Controller/tenant_contractor_list_controller.dart';

class TenantContractorDetailsController extends GetxController {
  late TenantContractorItem contractor;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    contractor = Get.arguments as TenantContractorItem? ??
        TenantContractorItem(
          id: "",
          name: "Annette Black",
          role: "Electrician",
          rating: 4.8,
          profileImage: "",
          phone: "",
          email: "",
          companyName: "",
        );
    if (contractor.id.isNotEmpty) {
      getContractorDetails();
    }
  }

  Future<void> getContractorDetails() async {
    isLoading = true;
    update();

    try {
      final response = await ApiServices.instance.getServices(AppApiUrl.instance.contractorById(contractor.id));
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          contractor = TenantContractorItem.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('getContractorDetails error', e);
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> onCallTap() async {
    if (contractor.phone.isEmpty) {
      Get.snackbar("Error", "Phone number not available");
      return;
    }
    final Uri url = Uri(scheme: 'tel', path: contractor.phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      Get.snackbar("Error", "Could not launch phone dialer");
    }
  }

  Future<void> onEmailTap() async {
    if (contractor.email.isEmpty) {
      Get.snackbar("Error", "Email not available");
      return;
    }
    final Uri url = Uri(scheme: 'mailto', path: contractor.email);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      Get.snackbar("Error", "Could not launch email client");
    }
  }

  Future<void> onMessageTap() async {
    await ChatNavigator.openChatWithParticipant(
      participantId: contractor.chatParticipantId,
      participantName: contractor.name,
      avatarUrl: contractor.profileImage.isNotEmpty
          ? contractor.profileImage
          : null,
    );
  }
}
