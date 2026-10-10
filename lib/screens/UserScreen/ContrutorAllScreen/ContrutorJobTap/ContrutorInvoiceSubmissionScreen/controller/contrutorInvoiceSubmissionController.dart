import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/controller/contrutorJobDetailsController.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class ContrutorInvoiceSubmissionController extends GetxController {
  late Rx<ContractorJobModel> job;

  final TextEditingController amountController = TextEditingController(text: '150.00');
  final TextEditingController notesController = TextEditingController();

  final RxString uploadedCertName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is ContractorJobModel) {
      job = (Get.arguments as ContractorJobModel).obs;
    } else {
      job = const ContractorJobModel(
        id: '1',
        refCode: '#JOB-1000',
        title: 'Kitchen sink leaking',
        address: 'Flat 3, 12 Park Lane, London, SW1A 1AA',
        priorityLabel: 'High',
        priorityColor: ConstColor.errorColor,
        description: 'Water dripping from pipe under kitchen sink.',
        mediaUrls: ['assets/images/home_screen_property.png'],
        assignedByLandlord: 'John Smith (Landlord)',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        dateTimeLabel: 'Today, 4:30 PM',
        status: ContractorJobStatus.inProgress,
      ).obs;
    }
  }

  void onUploadCertificate() {
    MediaPickerBottomSheet.show(
      onCamera: () {
        uploadedCertName.value = 'Safety_Certificate_2026.jpg';
      },
      onGallery: () {
        uploadedCertName.value = 'Gas_Certificate_2026.pdf';
      },
    );
  }

  void onSubmitForApproval() {
    if (amountController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter invoice amount');
      return;
    }
    if (notesController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter notes or breakdown');
      return;
    }

    final double amount = double.tryParse(amountController.text.trim()) ?? 150.00;

    final updatedJob = job.value.copyWith(
      status: ContractorJobStatus.completed,
      invoiceAmount: amount,
      invoiceNotes: notesController.text.trim(),
    );

    if (Get.isRegistered<ContrutorJobDetailsController>()) {
      Get.find<ContrutorJobDetailsController>().job.value = updatedJob;
      Get.find<ContrutorJobDetailsController>().job.refresh();
    }

    if (Get.isRegistered<ContrutorJobTapController>()) {
      Get.find<ContrutorJobTapController>().updateJob(updatedJob);
    }

    Get.back();
    AppSnackBar.success('Invoice submitted for approval');
  }

  @override
  void onClose() {
    amountController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
