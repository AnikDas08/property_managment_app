import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/controller/contrutorJobDetailsController.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class ContrutorScheduleVisitController extends GetxController {
  late Rx<ContractorJobModel> job;

  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is ContractorJobModel) {
      job = (Get.arguments as ContractorJobModel).obs;
    } else {
      job = const ContractorJobModel(
        id: '',
        refCode: '',
        title: '',
        address: '',
        priorityLabel: '',
        priorityColor: Colors.transparent,
        description: '',
        mediaUrls: [],
        assignedByLandlord: '',
        tenantName: '',
        tenantPhone: '',
        dateTimeLabel: '',
        status: ContractorJobStatus.pending,
      ).obs;
    }
  }

  Future<void> onSelectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      selectedDate = picked;
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      dateController.text = '${picked.year}-$month-$day';
    }
  }

  Future<void> onSelectTime(BuildContext context) async {
    final localizations = MaterialLocalizations.of(context);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) {
      selectedTime = picked;
      final formattedTime = localizations.formatTimeOfDay(picked, alwaysUse24HourFormat: false);
      timeController.text = formattedTime;
    }
  }

  Future<void> onConfirmVisit() async {
    if (dateController.text.trim().isEmpty) {
      AppSnackBar.error('Please select a visit date');
      return;
    }
    if (timeController.text.trim().isEmpty) {
      AppSnackBar.error('Please select a visit time');
      return;
    }
    if (messageController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter a message for tenant');
      return;
    }

    isLoading.value = true;
    update();

    try {
      final body = {
        "visitDate": dateController.text.trim(),
        "visitTime": timeController.text.trim(),
        "scheduleNotes": messageController.text.trim(),
      };

      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.maintenanceScheduleVisit(job.value.id),
        body: body,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        
        final updatedJob = job.value.copyWith(
          status: ContractorJobStatus.scheduled,
          visitDate: data != null ? data['scheduledDate'] ?? dateController.text.trim() : dateController.text.trim(),
          visitTime: data != null ? data['scheduledTime'] ?? timeController.text.trim() : timeController.text.trim(),
          visitMessage: data != null ? data['scheduleNotes'] ?? messageController.text.trim() : messageController.text.trim(),
        );

        if (Get.isRegistered<ContrutorJobDetailsController>()) {
          Get.find<ContrutorJobDetailsController>().job.value = updatedJob;
          Get.find<ContrutorJobDetailsController>().job.refresh();
        }

        if (Get.isRegistered<ContrutorJobTapController>()) {
          Get.find<ContrutorJobTapController>().updateJob(updatedJob);
        }

        Get.back();
        AppSnackBar.success('Visit scheduled successfully');
      }
    } catch (e) {
      errorLog('onConfirmVisit error', e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  @override
  void onClose() {
    dateController.dispose();
    timeController.dispose();
    messageController.dispose();
    super.onClose();
  }
}

