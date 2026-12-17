import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/BaseScreen/NavBar/controller/navbar_controller.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import '../../../../../BaseScreen/NotificationScreen/controller/notification_controller.dart';


class ContractorHomeTapController extends GetxController {
  final RxString contractorName = ' 👋'.obs;
  final RxString contractorImage = ''.obs;

  final RxString nextScheduleTime = ''.obs;
  final RxString nextScheduleDateTag = ''.obs;
  final RxString nextScheduleAddress = ''.obs;
  final RxString nextScheduleId = ''.obs;
  final RxBool hasNextSchedule = false.obs;

  final RxInt pendingReviewCount = 0.obs;
  final RxInt scheduledJobsCount = 0.obs;
  final RxInt inProgressCount = 0.obs;
  final RxInt completedCount = 0.obs;

  final RxInt unreadNotificationsCount = 0.obs;

  final RxBool isLoading = false.obs;

  final RxList<ContractorJobModel> upcomingJobs = <ContractorJobModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    getDashboardData();
  }

  Future<void> getDashboardData() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(AppApiUrl.instance.contractorDashboard);
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          // Parse contractor info
          final contractorInfo = data['contractor'];
          if (contractorInfo != null) {
            contractorName.value = '${contractorInfo['firstName'] ?? ''} 👋';
            contractorImage.value = contractorInfo['profileImage'] ?? '';
          }

          // Badge comes only from GET /notifications meta.unreadCount —
          // the dashboard's unreadNotificationsCount is not used (it
          // briefly showed a wrong "9+").
          NotificationController.refreshBadge();

          // Parse next schedule
          final nextSchedule = data['nextSchedule'];
          if (nextSchedule != null) {
            hasNextSchedule.value = true;
            nextScheduleTime.value = nextSchedule['scheduledTime'] ?? '';
            nextScheduleDateTag.value = nextSchedule['badgeDate'] ?? '';
            nextScheduleAddress.value = nextSchedule['location'] ?? '';
            nextScheduleId.value = nextSchedule['id'] ?? '';
          } else {
            hasNextSchedule.value = false;
          }

          // Parse overview
          final overview = data['overview'];
          if (overview != null) {
            pendingReviewCount.value = overview['pendingReviewCount'] ?? 0;
            scheduledJobsCount.value = overview['assignedJobsCount'] ?? 0;
            inProgressCount.value = overview['inProgressCount'] ?? 0;
            completedCount.value = overview['completedThisMonthCount'] ?? 0;
          }

          // Parse upcoming jobs
          final upcomingJobsData = data['upcomingJobs'];
          if (upcomingJobsData != null) {
            final items = upcomingJobsData['items'] as List<dynamic>? ?? [];
            upcomingJobs.value = items.map((item) {
              return ContractorJobModel(
                id: item['id']?.toString() ?? '',
                refCode: item['jobId']?.toString() ?? '',
                title: item['title']?.toString() ?? '',
                address: item['location']?.toString() ?? '',
                priorityLabel: _capitalize(item['priority']?.toString() ?? 'Low'),
                priorityColor: _getPriorityColor(item['priority']?.toString()),
                description: '', // Not in this API
                mediaUrls: item['image'] != null ? [item['image']] : [],
                assignedByLandlord: '',
                tenantName: '',
                tenantPhone: '',
                dateTimeLabel: item['dateFormatted']?.toString() ?? '',
                status: _parseStatus(item['contractorStatus']?.toString()),
                visitDate: item['scheduledDate']?.toString() ?? '',
                visitTime: item['scheduledTime']?.toString() ?? '',
              );
            }).toList();
          }
        }
      }
    } catch (e) {
      errorLog("getDashboardData error", e);
    } finally {
      isLoading.value = false;
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  Color _getPriorityColor(String? priority) {
    if (priority == 'urgent' || priority == 'high') return ConstColor.errorColor;
    if (priority == 'medium') return const Color(0xFFF59E0B);
    return ConstColor.primaryColor;
  }

  ContractorJobStatus _parseStatus(String? status) {
    switch (status) {
      case 'pending':
      case 'assigned':
        return ContractorJobStatus.pending;
      case 'scheduled':
        return ContractorJobStatus.scheduled;
      case 'in_progress':
        return ContractorJobStatus.inProgress;
      case 'invoice_submitted':
        // No invoiceSubmitted in ContractorJobStatus enum, treating as completed or inProgress based on requirement
        // Assuming completed for now since invoice is submitted after completion
        return ContractorJobStatus.completed;
      case 'completed':
        return ContractorJobStatus.completed;
      default:
        return ContractorJobStatus.pending;
    }
  }

  void onOpenDrawer(BuildContext context) {
    Scaffold.of(context).openDrawer();
  }

  void onNotificationTap() {
    Get.toNamed(AppRoutes.notificationScreen);
    // Empty callback for now
  }

  void onViewDetails() {
    if (hasNextSchedule.value && nextScheduleId.value.isNotEmpty) {
       // Ideally fetch job by ID or find in upcomingJobs, for now redirect to Job details dummy
       final job = upcomingJobs.firstWhere((j) => j.id == nextScheduleId.value, orElse: () => const ContractorJobModel(
          id: '0', refCode: '', title: '', address: '', priorityLabel: '', priorityColor: Colors.transparent, description: '', mediaUrls: [], assignedByLandlord: '', tenantName: '', tenantPhone: '', dateTimeLabel: '', status: ContractorJobStatus.pending
       ));
       if (job.id != '0') {
           Get.toNamed(AppRoutes.contractorJobDetailsScreen, arguments: job);
       }
    }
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
