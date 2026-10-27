import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';

class ChangePasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  void updatePassword() {
    if (formKey.currentState!.validate()) {
      // TODO: Implement password update API call
      Get.back();
      AppSnackBar.message('Password updated successfully');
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
