import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

enum ContractorJobStatus { pending, scheduled, inProgress, completed, cancelled, rejected, waitingApproval }

class ContractorJobModel {
  final String id;
  final String refCode;
  final String title;
  final String address;
  final String priorityLabel;
  final Color priorityColor;
  final String description;
  final List<String> mediaUrls;
  final String assignedByLandlord;
  final String tenantId;
  final String tenantName;
  final String tenantPhone;
  final String? tenantProfileImage;
  final String dateTimeLabel;
  final ContractorJobStatus status;
  final String? visitDate;
  final String? visitTime;
  final String? visitMessage;
  final double? invoiceAmount;
  final String? invoiceNotes;

  const ContractorJobModel({
    required this.id,
    required this.refCode,
    required this.title,
    required this.address,
    required this.priorityLabel,
    required this.priorityColor,
    required this.description,
    required this.mediaUrls,
    required this.assignedByLandlord,
    this.tenantId = '',
    required this.tenantName,
    required this.tenantPhone,
    this.tenantProfileImage,
    required this.dateTimeLabel,
    required this.status,
    this.visitDate,
    this.visitTime,
    this.visitMessage,
    this.invoiceAmount,
    this.invoiceNotes,
  });

  ContractorJobModel copyWith({
    ContractorJobStatus? status,
    String? visitDate,
    String? visitTime,
    String? visitMessage,
    double? invoiceAmount,
    String? invoiceNotes,
    String? tenantId,
    String? tenantProfileImage,
  }) {
    return ContractorJobModel(
      id: id,
      refCode: refCode,
      title: title,
      address: address,
      priorityLabel: priorityLabel,
      priorityColor: priorityColor,
      description: description,
      mediaUrls: mediaUrls,
      assignedByLandlord: assignedByLandlord,
      tenantId: tenantId ?? this.tenantId,
      tenantName: tenantName,
      tenantPhone: tenantPhone,
      tenantProfileImage: tenantProfileImage ?? this.tenantProfileImage,
      dateTimeLabel: dateTimeLabel,
      status: status ?? this.status,
      visitDate: visitDate ?? this.visitDate,
      visitTime: visitTime ?? this.visitTime,
      visitMessage: visitMessage ?? this.visitMessage,
      invoiceAmount: invoiceAmount ?? this.invoiceAmount,
      invoiceNotes: invoiceNotes ?? this.invoiceNotes,
    );
  }
}

class ContrutorJobTapController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'All'.obs;

  final List<String> statusFilterOptions = const [
    'All',
    'Pending',
    'Scheduled',
    'In Progress',
    'Completed',
  ];

  final RxList<ContractorJobModel> allJobs = <ContractorJobModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
    fetchJobs();
  }

  Future<void> fetchJobs() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(AppApiUrl.instance.contractorJobs);
      if (response != null && response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        allJobs.value = data.map((json) {
          final tenantObj = json['tenant'] is Map<String, dynamic>
              ? json['tenant']
              : (json['requestedBy'] is Map<String, dynamic> ? json['requestedBy'] : null);

          final String tenantIdVal = tenantObj != null
              ? (tenantObj['_id']?.toString() ??
                  tenantObj['id']?.toString() ??
                  '')
              : '';
          final String tenantNameVal = tenantObj != null
              ? (tenantObj['name']?.toString() ?? 'Tenant')
              : 'Tenant';
          final String tenantPhoneVal = tenantObj != null
              ? (tenantObj['phone']?.toString() ?? '')
              : '';
          final String? tenantImgPath = tenantObj != null
              ? tenantObj['profileImage']?.toString()
              : null;

          return ContractorJobModel(
            id: json['_id']?.toString() ?? '',
            refCode: json['jobId']?.toString() ?? '',
            title: json['issueTitle']?.toString() ?? '',
            address: json['property'] != null ? json['property']['streetAddress']?.toString() ?? '' : '',
            priorityLabel: _capitalize(json['priority']?.toString() ?? 'Low'),
            priorityColor: _getPriorityColor(json['priority']?.toString()),
            description: json['description']?.toString() ?? '',
            mediaUrls: _parseMediaUrls(json),
            assignedByLandlord: json['landlord'] != null ? json['landlord']['name']?.toString() ?? '' : '',
            tenantId: tenantIdVal,
            tenantName: tenantNameVal,
            tenantPhone: tenantPhoneVal,
            tenantProfileImage: tenantImgPath,
            dateTimeLabel: json['timeAgo']?.toString() ?? '',
            status: _parseStatus(json['status']?.toString()),
            visitDate: json['scheduledDate']?.toString(),
            visitTime: json['scheduledTime']?.toString(),
            invoiceAmount: double.tryParse(json['invoiceAmount']?.toString() ?? ''),
            invoiceNotes: json['invoiceNotes']?.toString(),
          );
        }).toList();
      }
    } catch (e) {
      errorLog('fetchJobs error', e);
    } finally {
      isLoading.value = false;
    }
  }

  List<String> _parseMediaUrls(Map<String, dynamic> json) {
    List<String> urls = [];
    if (json['attachments'] != null && json['attachments'] is List) {
      for (var item in json['attachments']) {
        if (item != null && item.toString().trim().isNotEmpty) {
          final resolved = AppApiUrl.resolveImageUrl(item.toString());
          if (resolved.isNotEmpty) {
            urls.add(resolved);
          }
        }
      }
    }
    return urls;
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  Color _getPriorityColor(String? priority) {
    if (priority == 'urgent' || priority == 'high') return ConstColor.errorColor;
    if (priority == 'medium') return const Color(0xFFF59E0B);
    return ConstColor.primaryColor; // Low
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
      case 'completed':
        return ContractorJobStatus.completed;
      case 'cancelled':
        return ContractorJobStatus.cancelled;
      case 'rejected':
      case 'invoice_rejected':
        return ContractorJobStatus.rejected;
      case 'waiting_approval':
        return ContractorJobStatus.waitingApproval;
      default:
        return ContractorJobStatus.pending;
    }
  }

  List<ContractorJobModel> get filteredJobs {
    return allJobs.where((job) {
      final matchesQuery = searchQuery.value.isEmpty ||
          job.title.toLowerCase().contains(searchQuery.value) ||
          job.address.toLowerCase().contains(searchQuery.value) ||
          job.refCode.toLowerCase().contains(searchQuery.value);

      final filter = selectedStatusFilter.value;
      if (!matchesQuery) return false;

      if (filter == 'All') return true;
      
      // Map dropdown filter options strictly to enum statuses
      if (filter == 'Pending') {
        return job.status == ContractorJobStatus.pending;
      }
      if (filter == 'Scheduled') {
        return job.status == ContractorJobStatus.scheduled;
      }
      if (filter == 'In Progress') {
        return job.status == ContractorJobStatus.inProgress;
      }
      if (filter == 'Completed') {
        return job.status == ContractorJobStatus.completed;
      }

      return false;
    }).toList();
  }

  void onStatusFilterChanged(String? newStatus) {
    if (newStatus != null) {
      selectedStatusFilter.value = newStatus;
    }
  }

  void onJobTap(ContractorJobModel job) {
    Get.toNamed(AppRoutes.contractorJobDetailsScreen, arguments: job);
  }

  void updateJob(ContractorJobModel updatedJob) {
    final index = allJobs.indexWhere((j) => j.id == updatedJob.id);
    if (index != -1) {
      allJobs[index] = updatedJob;
      allJobs.refresh();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
