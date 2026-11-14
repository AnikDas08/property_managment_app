import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/service/chat/chat_navigator.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/utils/phone_dialer.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class ContrutorJobDetailsController extends GetxController {
  late Rx<ContractorJobModel> job;
  final RxBool isLoading = false.obs;
  final RxBool isStartingJob = false.obs;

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
        description:
            'Water dripping from pipe under kitchen sink. Tenant reports it started this morning. Access via front door — tenant will be home after 1 PM.',
        mediaUrls: [
          'assets/images/home_screen_property.png',
          'assets/images/home_screen_property.png',
          'assets/images/home_screen_property.png',
        ],
        assignedByLandlord: 'John Smith (Landlord)',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        dateTimeLabel: 'Today, 4:30 PM',
        status: ContractorJobStatus.pending,
      ).obs;
    }
  }

  Future<void> getJobDetails() async {
    isLoading.value = true;
    // Mock API Call here for now
    await Future.delayed(const Duration(seconds: 1)); 
    isLoading.value = false;
  }

  void onAcceptAndScheduleVisit() {
    Get.toNamed(AppRoutes.contractorScheduleVisitScreen, arguments: job.value);
  }

  Future<void> onCallTenant() async {
    await openPhoneDialer(job.value.tenantPhone);
  }

  Future<void> onMessageTenant() async {
    await ChatNavigator.openChatWithParticipant(
      participantId: job.value.tenantId,
      participantName: job.value.tenantName,
      avatarUrl: job.value.tenantProfileImage,
    );
  }

  Future<void> onStartJob() async {
    isStartingJob.value = true;
    try {
      final response = await ApiServices.instance.patchServices(
        url: AppApiUrl.instance.maintenanceStartJob(job.value.id),
      );

      if (response != null && response['success'] == true) {
        // Update local state to inProgress
        final updatedJob = job.value.copyWith(
          status: ContractorJobStatus.inProgress,
        );
        job.value = updatedJob;
        job.refresh();

        // Update in list
        if (Get.isRegistered<ContrutorJobTapController>()) {
          Get.find<ContrutorJobTapController>().updateJob(updatedJob);
        }

        AppSnackBar.success('Job started successfully');
      }
    } catch (e) {
      errorLog('onStartJob error', e);
    } finally {
      isStartingJob.value = false;
    }
  }

  void onReject() {
    Get.back();
  }

  void onFinishAndSubmitInvoice() {
    Get.toNamed(AppRoutes.contractorInvoiceSubmissionScreen, arguments: job.value);
  }

  void onJobCompletedTap() {
    Get.back();
  }
}

