import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/controller/contrutorJobDetailsController.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class ContrutorInvoiceSubmissionController extends GetxController {
  late Rx<ContractorJobModel> job;

  final TextEditingController amountController = TextEditingController(text: '150.00');
  final TextEditingController notesController = TextEditingController();

  final RxString uploadedCertName = ''.obs;
  final RxString uploadedCertPath = ''.obs;
  final RxBool isSubmitting = false.obs;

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
      onCamera: () async {
        final XFile? file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (file != null) {
          uploadedCertName.value = file.name;
          uploadedCertPath.value = file.path;
        }
      },
      onGallery: () async {
        final XFile? file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (file != null) {
          uploadedCertName.value = file.name;
          uploadedCertPath.value = file.path;
        }
      },
    );
  }

  Future<void> onSubmitForApproval() async {
    if (amountController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter invoice amount');
      return;
    }

    final double? amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppSnackBar.error('Please enter a valid invoice amount');
      return;
    }

    isSubmitting.value = true;
    try {
      final String notesText = notesController.text.trim();
      final Map<String, dynamic> dataMap = {
        'invoiceAmount': amount,
        'invoiceNotes': notesText,
        'completionNotes': notesText,
      };

      final Map<String, dynamic> body = {
        'data': jsonEncode(dataMap),
        ...dataMap,
      };

      final List<Map<String, String>> files = [];
      if (uploadedCertPath.value.isNotEmpty) {
        files.add({
          'name': 'certificates',
          'path': uploadedCertPath.value,
        });
      }

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.maintenanceSubmitInvoice(job.value.id),
        method: 'PATCH',
        body: body,
        files: files,
      );

      appLog("Submit Invoice Response: $response");

      if (response != null &&
          (response['success'] == true || response['data'] != null || response['_id'] != null)) {
        ContractorJobStatus newStatus = ContractorJobStatus.waitingApproval;
        if (response['data'] != null && response['data']['status'] != null) {
          final statusStr = response['data']['status'].toString();
          if (statusStr == 'completed') {
            newStatus = ContractorJobStatus.completed;
          } else if (statusStr == 'waiting_approval') {
            newStatus = ContractorJobStatus.waitingApproval;
          }
        }

        final updatedJob = job.value.copyWith(
          status: newStatus,
          invoiceAmount: amount,
          invoiceNotes: notesText.isNotEmpty ? notesText : null,
        );

        if (Get.isRegistered<ContrutorJobDetailsController>()) {
          Get.find<ContrutorJobDetailsController>().job.value = updatedJob;
          Get.find<ContrutorJobDetailsController>().job.refresh();
        }

        if (Get.isRegistered<ContrutorJobTapController>()) {
          Get.find<ContrutorJobTapController>().updateJob(updatedJob);
          Get.find<ContrutorJobTapController>().fetchJobs();
        }

        Get.back();
        AppSnackBar.success(response['message']?.toString() ?? 'Invoice submitted for approval');
      }
    } catch (e) {
      errorLog('onSubmitForApproval error', e);
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
