import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class ChangePasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final RxBool isSubmitting = false.obs;

  Future<void> updatePassword() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isSubmitting.value) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isSubmitting.value = true;
    update();

    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.changePassword,
        body: {
          'currentPassword': currentPasswordController.text.trim(),
          'newPassword': newPasswordController.text.trim(),
          'confirmPassword': confirmPasswordController.text.trim(),
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'Password updated successfully';
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to update password');
      }
    } catch (e) {
      errorLog('updatePassword', e);
      AppSnackBar.error('Failed to update password');
    } finally {
      isSubmitting.value = false;
      update();
    }
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
