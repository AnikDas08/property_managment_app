import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/controller/contrutorJobDetailsController.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class ContrutorScheduleVisitController extends GetxController {
  late Rx<ContractorJobModel> job;

  final TextEditingController dateController = TextEditingController(text: '22-11-2026');
  final TextEditingController timeController = TextEditingController(text: '11:30 AM');
  final TextEditingController messageController = TextEditingController();

  DateTime selectedDate = DateTime(2026, 11, 22);
  TimeOfDay selectedTime = const TimeOfDay(hour: 11, minute: 30);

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
      dateController.text = '$day-$month-${picked.year}';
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

  void onConfirmVisit() {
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

    final updatedJob = job.value.copyWith(
      status: ContractorJobStatus.scheduled,
      visitDate: dateController.text.trim(),
      visitTime: timeController.text.trim(),
      visitMessage: messageController.text.trim(),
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

  @override
  void onClose() {
    dateController.dispose();
    timeController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
