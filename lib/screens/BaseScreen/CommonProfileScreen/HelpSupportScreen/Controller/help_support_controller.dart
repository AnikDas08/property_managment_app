import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../utils/log_print.dart';

class FaqItem {
  final String id;
  final String question;
  final String answer;

  FaqItem({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
    );
  }
}

class HelpSupportController extends GetxController {
  final RxList<FaqItem> faqList = <FaqItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }

  Future<void> fetchFaqs() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final role = await StorageServices.instance.getRole();
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.faqs,
        queryParameters: {
          'role': role.isNotEmpty ? role.toLowerCase() : 'landlord',
        },
      );

      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        faqList.value = list
            .whereType<Map>()
            .map((e) => FaqItem.fromJson(Map<String, dynamic>.from(e)))
            .where((f) => f.question.isNotEmpty)
            .toList();
      } else {
        hasError.value = true;
        faqList.clear();
      }
    } catch (e) {
      errorLog('fetchFaqs', e);
      hasError.value = true;
      faqList.clear();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void contactLandlord() {
    Get.toNamed(AppRoutes.contactSupportScreen);
  }
}
