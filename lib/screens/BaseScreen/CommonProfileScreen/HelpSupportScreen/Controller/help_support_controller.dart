import 'package:get/get.dart';

class FaqItem {
  final String question;
  final String answer;

  FaqItem({required this.question, required this.answer});
}

class HelpSupportController extends GetxController {
  final List<FaqItem> faqList = [
    FaqItem(
      question: "How do I add a new property?",
      answer: "Tap the + button on the bottom navigation bar and select \"Add Property\". Fill in the address, rent amount, bedrooms, and upload photos. Your property will appear in your portfolio immediately.",
    ),
    FaqItem(
      question: "How do I invite a tenant?",
      answer: "Go to your property details and select 'Invite Tenant'. You can send them an invitation link via email.",
    ),
    FaqItem(
      question: "How does rent collection work?",
      answer: "Rent collection is automated. Tenants pay through the app, and funds are deposited directly into your linked bank account.",
    ),
    FaqItem(
      question: "Can I export financial reports?",
      answer: "Yes, you can export your financial data as a CSV or PDF file from the Finance screen.",
    ),
    FaqItem(
      question: "How do I log a maintenance issue?",
      answer: "Navigate to the Maintenance tab and tap 'Log Issue' to record a new maintenance request.",
    ),
    FaqItem(
      question: "How are contractors assigned?",
      answer: "You can assign issues to contractors from your directory, or they can be automatically assigned based on your preferences.",
    ),
    FaqItem(
      question: "What compliance documents should I track?",
      answer: "You should track gas safety certificates, EPCs, EICRs, and other mandatory property compliance documents.",
    ),
    FaqItem(
      question: "How do I change my password?",
      answer: "Go to Profile > Change Password, enter your current password, and choose a new one.",
    ),
    FaqItem(
      question: "How do I cancel my subscription?",
      answer: "Navigate to Profile > Subscription and select 'Cancel Subscription'. Follow the on-screen prompts.",
    ),
  ];

  void contactLandlord() {
    // TODO: Implement contact landlord / support action
    Get.snackbar('Contact', 'Redirecting to support...', snackPosition: SnackPosition.BOTTOM);
  }
}
