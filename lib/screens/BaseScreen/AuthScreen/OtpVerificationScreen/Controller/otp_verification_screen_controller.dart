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
  /// Resend cooldown: 2.5 minutes.
  static const int resendCooldownSeconds = 150;
  final RxInt secondsRemaining = resendCooldownSeconds.obs;

  /// `02:30` style countdown text.
  String get countdownText {
    final s = secondsRemaining.value;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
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
    secondsRemaining.value = resendCooldownSeconds;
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
      } else if (purpose == 'resetPassword') {
        final response = await _api.post(
          AppApiUrl.instance.forgotVerifyOtp,
          data: {
            "email": email,
            "oneTimeCode": otpController.text.trim(), // sent as string
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = response.data;
          if (data["success"] == true) {
            final resetToken = data["data"]?.toString() ?? "";
            if (resetToken.isNotEmpty) {
              await _storage.setResetToken(resetToken);
              AppSnackBar.success(data["message"] ?? "Verification successful.");
              Get.toNamed(AppRoutes.createNewPasswordScreen);
            } else {
              AppSnackBar.error("Failed to retrieve reset token");
            }
          } else {
            AppSnackBar.error(data["message"] ?? "OTP verification failed");
          }
        }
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

  final RxBool isResending = false.obs;

  /// POST /auth/resend-otp {email} — same for sign up and reset password.
  /// The countdown restarts only when the server accepted the request.
  Future<void> onResendCode() async {
    if (secondsRemaining.value > 0 || isResending.value) return;
    if (email.isEmpty) {
      AppSnackBar.error("Email not found. Please go back and try again.");
      return;
    }

    isResending.value = true;
    try {
      final response = await _api.post(
        AppApiUrl.instance.resendOtp,
        data: {"email": email},
      );
      final data = response.data;
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data is Map &&
          data["success"] == true) {
        otpController.clear();
        _startTimer();
        AppSnackBar.success(
          data["message"]?.toString() ?? "A new code has been sent to your email.",
        );
      } else {
        AppSnackBar.error(
          (data is Map ? data["message"]?.toString() : null) ??
              "Failed to resend code",
        );
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      AppSnackBar.error(
        e.response == null
            ? "Network error. Please check your connection."
            : (data is Map ? data["message"]?.toString() : null) ??
                "Failed to resend code",
      );
    } catch (e) {
      AppSnackBar.error("Failed to resend code");
    } finally {
      isResending.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}