import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class ContactSupportController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();
  final RxBool isSubmitting = false.obs;

  @override
  void onClose() {
    subjectController.dispose();
    messageController.dispose();
    super.onClose();
  }

  Future<void> submitSupport() async {
    if (isSubmitting.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    update();
    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.supports,
        body: {
          'subject': subjectController.text.trim(),
          'message': messageController.text.trim(),
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        AppSnackBar.success(
          response['message']?.toString() ?? 'Support request sent',
        );
        Get.back();
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to send support request');
      }
    } catch (e) {
      errorLog('submitSupport', e);
      AppSnackBar.error('Failed to send support request');
    } finally {
      isSubmitting.value = false;
      update();
    }
  }
}
