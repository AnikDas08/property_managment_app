import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/non_auth_api.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../service/SocketService/socket_service.dart';

class SignInScreenController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  
  final _api = NonAuthApi.instance.sendRequest;
  final _storage = StorageServices.instance;

  Future<void> onSignIn() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    
    try {
      final response = await _api.post(
        AppApiUrl.instance.singIn,
        data: {
          "email": emailController.text.trim(),
          "password": passwordController.text,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data["success"] == true) {
          final responseData = data["data"];
          
          // Save tokens
          await _storage.setToken(responseData["token"]);
          await _storage.setRefreshToken(responseData["refreshToken"]);
          
          // Save user data
          final userData = responseData["data"];
          final String role = (userData?["role"] ?? "landlord").toString();
          await _storage.setAppRoll(role);
          await _storage.setLogDedData(userData);
          selectedUserRole = appUserTypeFromString(role);
          
          SocketService.connect();

          AppSnackBar.success(data["message"] ?? "Login successfully");
          
          Get.offAllNamed(AppRoutes.navBar);
        } else {
          AppSnackBar.error(data["message"] ?? "Login failed");
        }
      }
    } catch (e) {
      if (e is num) {
         // It might be DioException handled earlier, but let's just log and show error
      } else {
         AppSnackBar.error("Please Write correct email or password");
      }
    } finally {
      isLoading.value = false;
    }
  }

  void onGoogleSignIn() {
    // TODO: integrate Google Sign-In
  }

  void goToForgotPassword() => Get.toNamed(AppRoutes.forgotPasswordScreen);

  void goToSignUp() => Get.toNamed(AppRoutes.signUpScreen);

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}