import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/non_auth_api.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class CreateNewPasswordScreenController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final RxBool isLoading = false.obs;

  final RxBool hasMinLength = false.obs;
  final RxBool hasNumber = false.obs;
  final RxBool hasUppercase = false.obs;
  
  final _api = NonAuthApi.instance.sendRequest;
  final _storage = StorageServices.instance;

  void onPasswordChanged(String value) {
    hasMinLength.value = value.length >= 8;
    hasNumber.value = value.contains(RegExp(r'[0-9]'));
    hasUppercase.value = value.contains(RegExp(r'[A-Z]'));
  }

  String? confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return "This field is required";
    if (value != newPasswordController.text) return "Passwords do not match";
    return null;
  }

  Future<void> onUpdatePassword() async {
    if (!formKey.currentState!.validate()) return;
    if (!(hasMinLength.value && hasNumber.value && hasUppercase.value)) return;

    isLoading.value = true;
    
    try {
      final resetToken = await _storage.getResetToken();

      final response = await _api.post(
        AppApiUrl.instance.resetPassword,
        data: {
          "newPassword": newPasswordController.text,
          "confirmPassword": confirmPasswordController.text,
        },
        options: Options(
          headers: {
            "resettoken": resetToken,
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data["success"] == true) {
          AppSnackBar.success(data["message"] ?? "Password reset successfully.");
          await _storage.clearResetToken();
          Get.offNamed(AppRoutes.passwordUpdatedScreen);
        } else {
          AppSnackBar.error(data["message"] ?? "Failed to reset password");
        }
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final responseData = e.response?.data;
        final message = responseData?["message"] ?? "Failed to reset password. Please try again.";
        AppSnackBar.error(message);
      } else {
        AppSnackBar.error("Network error. Please check your connection.");
      }
    } catch (e) {
      AppSnackBar.error("Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}