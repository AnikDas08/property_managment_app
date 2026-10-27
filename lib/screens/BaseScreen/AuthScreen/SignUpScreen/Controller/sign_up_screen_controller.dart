import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/non_auth_api.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class SignUpScreenController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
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
    if (value != passwordController.text) return "Passwords do not match";
    return null;
  }

  Future<void> onCreateAccount() async {
    if (!formKey.currentState!.validate()) return;
    if (!(hasMinLength.value && hasNumber.value && hasUppercase.value)) return;

    isLoading.value = true;
    
    try {
      final role = await _storage.getSelectedRole() ?? "landlord";

      final response = await _api.post(
        AppApiUrl.instance.register,
        data: {
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "password": passwordController.text,
          "role": role,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data["success"] == true) {
          AppSnackBar.success(data["message"] ?? "Account created successfully. Please verify your email.");
          
          Get.toNamed(
            AppRoutes.otpVerificationScreen,
            arguments: {
              'email': emailController.text.trim(),
              'purpose': 'signUp'
            },
          );
        } else {
          AppSnackBar.error(data["message"] ?? "Failed to create account");
        }
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final responseData = e.response?.data;
        final message = responseData?["message"] ?? "Registration failed. Please try again.";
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}