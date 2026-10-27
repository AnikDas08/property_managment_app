import 'package:get/get.dart';

class LandlordSubscriptionController extends GetxController {
  final List<String> features = [
    "Up to 20 properties",
    "Unlimited tenants",
    "Compliance tracking",
    "Priority support",
  ];

  void managePlan() {
    Get.snackbar('Manage Plan', 'Redirecting to subscription management...', snackPosition: SnackPosition.BOTTOM);
  }
}
