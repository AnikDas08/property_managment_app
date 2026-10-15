import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/non_auth_api.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class OtpVerificationScreenController extends GetxController {
  final otpController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxInt secondsRemaining = 59.obs;
  Timer? _timer;

  late final String email;
  late final String purpose; // 'resetPassword' | 'signUp'
  
  final _api = NonAuthApi.instance.sendRequest;
  final _storage = StorageServices.instance;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    email = args['email'] ?? '';
    purpose = args['purpose'] ?? 'resetPassword';
    _startTimer();
  }

  void _startTimer() {
    secondsRemaining.value = 59;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value == 0) {
        timer.cancel();
      } else {
        secondsRemaining.value--;
      }
    });
  }

  Future<void> onVerify() async {
    if (otpController.text.trim().length != 6) {
      AppSnackBar.error("Enter the 6-digit code");
      return;
    }

    isLoading.value = true;
    
    try {
      if (purpose == 'signUp') {
        final response = await _api.post(
          AppApiUrl.instance.registerVerifyOtp,
          data: {
            "email": email,
            "oneTimeCode": int.tryParse(otpController.text.trim()),
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = response.data;
          if (data["success"] == true) {
            AppSnackBar.success(data["message"] ?? "Email verified successfully.");
            Get.offAllNamed(AppRoutes.signInScreen);
          } else {
            AppSnackBar.error(data["message"] ?? "OTP verification failed");
          }
        }
      } else {
        // Handle reset password OTP verification here if needed later
        // ...
        
        await Future.delayed(const Duration(seconds: 2));
        Get.toNamed(AppRoutes.createNewPasswordScreen);
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final responseData = e.response?.data;
        final message = responseData?["message"] ?? "OTP verification failed. Please try again.";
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

  void onResendCode() {
    if (secondsRemaining.value > 0) return;
    otpController.clear();
    _startTimer();
    // TODO: trigger resend-code API call
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}