import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';

enum ContractorJobStatus { pending, scheduled, inProgress, completed }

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
  final String tenantName;
  final String tenantPhone;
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
    required this.tenantName,
    required this.tenantPhone,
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
      tenantName: tenantName,
      tenantPhone: tenantPhone,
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

  final RxList<ContractorJobModel> allJobs = <ContractorJobModel>[
    const ContractorJobModel(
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
    ),
    const ContractorJobModel(
      id: '2',
      refCode: '#JOB-1001',
      title: 'Boiler not working',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'High',
      priorityColor: ConstColor.errorColor,
      description: 'Boiler pressure low and pilot light went off.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Tomorrow, 10:00 AM',
      status: ContractorJobStatus.pending,
    ),
    const ContractorJobModel(
      id: '3',
      refCode: '#JOB-1003',
      title: 'Radiator not heating',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Medium',
      priorityColor: ConstColor.contractorIconColor,
      description: 'Radiator in bedroom stays cold when heating is on.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Mar 12, 3:00 PM',
      status: ContractorJobStatus.inProgress,
      invoiceAmount: 150.00,
    ),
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
      id: '5',
      refCode: '#JOB-1005',
      title: 'Tap replacement',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Low',
      priorityColor: ConstColor.tenantIconColor,
      description: 'Bathroom tap washer worn.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Mar 1, 2025',
      status: ContractorJobStatus.pending,
    ),
    const ContractorJobModel(
      id: '6',
      refCode: '#JOB-1006',
      title: 'Pipe valve replacement',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'Medium',
      priorityColor: ConstColor.contractorIconColor,
      description: 'Water valve replaced under kitchen counter.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Feb 18, 2025',
      status: ContractorJobStatus.completed,
    ),
    const ContractorJobModel(
      id: '7',
      refCode: '#JOB-1007',
      title: 'Annual gas check',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'High',
      priorityColor: ConstColor.errorColor,
      description: 'Gas safety inspection CP12 completed.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Jan 30, 2025',
      status: ContractorJobStatus.completed,
    ),
    const ContractorJobModel(
      id: '8',
      refCode: '#JOB-1008',
      title: 'Hallway pipe leaking',
      address: '12 Park Lane · Flat 2A',
      priorityLabel: 'High',
      priorityColor: ConstColor.errorColor,
      description: 'Minor drip near entrance floorboard.',
      mediaUrls: ['assets/images/home_screen_property.png'],
      assignedByLandlord: 'John Smith (Landlord)',
      tenantName: 'Sarah Johnson',
      tenantPhone: '+44 7700 900456',
      dateTimeLabel: 'Tomorrow, 11:30 AM',
      status: ContractorJobStatus.pending,
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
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
      if (filter == 'Pending') return job.status == ContractorJobStatus.pending;
      if (filter == 'Scheduled') return job.status == ContractorJobStatus.scheduled;
      if (filter == 'In Progress') return job.status == ContractorJobStatus.inProgress;
      if (filter == 'Completed') return job.status == ContractorJobStatus.completed;

      return true;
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
