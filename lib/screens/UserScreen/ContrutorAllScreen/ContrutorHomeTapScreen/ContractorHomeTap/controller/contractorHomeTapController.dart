import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/BaseScreen/NavBar/controller/navbar_controller.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';

class ContractorHomeTapController extends GetxController {
  final RxString contractorName = 'Sarah 👋'.obs;
  final RxString nextScheduleTime = '4:30 PM'.obs;
  final RxString nextScheduleDateTag = 'Today · 4 Oct'.obs;
  final RxString nextScheduleAddress = '12 Park Lane · Flat 2A'.obs;

  final RxInt pendingReviewCount = 1.obs;
  final RxInt scheduledJobsCount = 2.obs;
  final RxInt inProgressCount = 3.obs;
  final RxInt completedCount = 2.obs;

  final RxList<ContractorJobModel> upcomingJobs = <ContractorJobModel>[
    const ContractorJobModel(
      id: '4',
      refCode: '#JOB-1004',
      title: 'Window latch broken',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Low',
      priorityColor: ConstColor.tenantIconColor,
      description: 'Living room window latch handle loose.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Mar 14, 11:30 AM',
      status: ContractorJobStatus.scheduled,
      visitDate: '14-03-2026',
      visitTime: '11:30 AM',
    ),
    const ContractorJobModel(
      id: '4b',
      refCode: '#JOB-1004',
      title: 'Window latch broken',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Low',
      priorityColor: ConstColor.tenantIconColor,
      description: 'Living room window latch handle loose.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Mar 14, 11:30 AM',
      status: ContractorJobStatus.scheduled,
      visitDate: '14-03-2026',
      visitTime: '11:30 AM',
    ),
    const ContractorJobModel(
      id: '4c',
      refCode: '#JOB-1004',
      title: 'Window latch broken',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Low',
      priorityColor: ConstColor.tenantIconColor,
      description: 'Living room window latch handle loose.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Mar 14, 11:30 AM',
      status: ContractorJobStatus.scheduled,
      visitDate: '14-03-2026',
      visitTime: '11:30 AM',
    ),
  ].obs;

  void onOpenDrawer(BuildContext context) {
    Scaffold.of(context).openDrawer();
  }

  void onNotificationTap() {
    // Empty callback for now
  }

  void onViewDetails() {
    const inProgressJob = ContractorJobModel(
      id: '3',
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
      status: ContractorJobStatus.inProgress,
    );
    Get.toNamed(AppRoutes.contractorJobDetailsScreen, arguments: inProgressJob);
  }

  void onStatusCardTap(String statusFilter) {
    if (Get.isRegistered<ContrutorJobTapController>()) {
      Get.find<ContrutorJobTapController>().onStatusFilterChanged(statusFilter);
    }
    if (Get.isRegistered<NavbarController>()) {
      Get.find<NavbarController>().onTapValueChange(1); // Jobs tab
    } else {
      Get.toNamed(AppRoutes.contractorJobTapScreen);
    }
  }

  void onUpcomingJobsViewAll() {
    onStatusCardTap('Scheduled');
  }

  void onUpcomingJobTap(ContractorJobModel job) {
    Get.toNamed(AppRoutes.contractorJobDetailsScreen, arguments: job);
  }
}
