import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';

class ContrutorJobDetailsController extends GetxController {
  late Rx<ContractorJobModel> job;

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

  void onAcceptAndScheduleVisit() {
    Get.toNamed(AppRoutes.contractorScheduleVisitScreen, arguments: job.value);
  }

  void onReject() {
    Get.back();
  }

  void onStartJob() {
    job.value = job.value.copyWith(status: ContractorJobStatus.inProgress);
    job.refresh();

    if (Get.isRegistered<ContrutorJobTapController>()) {
      Get.find<ContrutorJobTapController>().updateJob(job.value);
    }
  }

  void onFinishAndSubmitInvoice() {
    Get.toNamed(AppRoutes.contractorInvoiceSubmissionScreen, arguments: job.value);
  }

  void onJobCompletedTap() {
    Get.back();
  }
}
