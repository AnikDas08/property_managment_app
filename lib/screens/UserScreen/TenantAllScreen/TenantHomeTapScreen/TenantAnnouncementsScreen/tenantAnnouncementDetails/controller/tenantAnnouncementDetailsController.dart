import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import '../../tenantAnnouncements/controller/tenantAnnouncementsController.dart';

class TenantAnnouncementDetailsController extends GetxController {
  final isLoading = false.obs;
  late Rx<TenantAnnouncementModel> announcement;

  @override
  void onInit() {
    super.onInit();
    
    // Default fallback model
    announcement = const TenantAnnouncementModel(
      id: '',
      title: '',
      categoryLabel: ConstString.maintenance,
      dateLabel: '',
      imageUrl: null,
      description: '',
      authorName: '',
      authorSubtitle: '',
    ).obs;

    String announcementId = '';
    if (Get.arguments != null) {
      if (Get.arguments is String) {
        announcementId = Get.arguments as String;
      } else if (Get.arguments is TenantAnnouncementModel) {
        announcementId = (Get.arguments as TenantAnnouncementModel).id;
      }
    }

    if (announcementId.isNotEmpty) {
      fetchAnnouncementDetails(announcementId);
    }
  }

  Future<void> fetchAnnouncementDetails(String id) async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantAnnouncementById(id),
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          announcement.value = TenantAnnouncementModel.fromJson(data);
        }
      }
    } catch (e) {
      errorLog("fetchAnnouncementDetails", e);
    } finally {
      isLoading.value = false;
    }
  }
}
