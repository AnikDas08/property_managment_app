import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/non_auth_api.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class ForgotPasswordScreenController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final RxBool isLoading = false.obs;
  
  final _api = NonAuthApi.instance.sendRequest;

  Future<void> onSendCode() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    
    try {
      final response = await _api.post(
        AppApiUrl.instance.forgotPassword,
        data: {
          "email": emailController.text.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data["success"] == true) {
          AppSnackBar.success(data["message"] ?? "OTP sent successfully");
          
          Get.toNamed(
            AppRoutes.otpVerificationScreen,
            arguments: {
              'email': emailController.text.trim(),
              'purpose': 'resetPassword'
            },
          );
        } else {
          AppSnackBar.error(data["message"] ?? "Failed to send OTP");
        }
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final responseData = e.response?.data;
        final message = responseData?["message"] ?? "Failed to send OTP. Please try again.";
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

  void goToSignIn() => Get.back();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
