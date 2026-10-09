import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/TenantAllScreen/telentMaintenanceTapScreen/maintenanceIssue/controller/maintenanceIssueContrller.dart';

class ViewAllContractorAssignController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();
  final RxString searchQuery = ''.obs;
  late MaintenanceIssueModel currentIssue;

  final List<ContractorModel> allContractors = const [
    ContractorModel(
      id: 'c1',
      name: 'Electric Fix',
      roleLabel: 'Electrician',
      roleColor: ConstColor.contractorIconColor,
      avatarUrl: 'assets/images/home_screen_property.png',
      isSuggested: true,
    ),
    ContractorModel(
      id: 'c2',
      name: 'Heating Co.',
      roleLabel: 'Heating engineer',
      roleColor: ConstColor.contractorIconColor,
      avatarUrl: 'assets/images/home_screen_property.png',
      isSuggested: false,
    ),
    ContractorModel(
      id: 'c3',
      name: 'Plumber Pro',
      roleLabel: 'Plumber',
      roleColor: ConstColor.primaryColor,
      avatarUrl: 'assets/images/home_screen_property.png',
      isSuggested: false,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is MaintenanceIssueModel) {
      currentIssue = Get.arguments as MaintenanceIssueModel;
    } else if (Get.isRegistered<MaintenanceIssueContrller>()) {
      currentIssue = Get.find<MaintenanceIssueContrller>().issue.value;
    } else {
      currentIssue = const MaintenanceIssueModel(
        id: '1',
        refCode: '#REQ-009',
        title: 'Bathroom basin cracked',
        description: 'Crack in bathroom basin',
        propertyName: '12 Park Lane',
        unitLabel: 'Flat 2A',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        issueType: IssueTypeModel(
          id: 'electrician',
          label: 'Electrician',
          color: ConstColor.contractorIconColor,
          bg: ConstColor.contractorIconBg,
        ),
        priority: IssuePriority.urgent,
        status: IssueStatus.open,
        photoUrls: ['assets/images/home_screen_property.png'],
        videoCount: 0,
        reportedAgoLabel: '4h ago',
        tenantPays: true,
        isTenantReported: true,
      );
    }

    searchTextController.addListener(() {
      searchQuery.value = searchTextController.text.trim().toLowerCase();
    });
  }

  List<ContractorModel> get filteredContractors {
    if (searchQuery.value.isEmpty) {
      return allContractors;
    }
    return allContractors.where((contractor) {
      final nameMatch = contractor.name.toLowerCase().contains(searchQuery.value);
      final roleMatch = contractor.roleLabel.toLowerCase().contains(searchQuery.value);
      return nameMatch || roleMatch;
    }).toList();
  }

  void assignContractor(ContractorModel contractor) {
    if (Get.isRegistered<MaintenanceIssueContrller>()) {
      Get.find<MaintenanceIssueContrller>().assignContractor(contractor);
    }
    Get.back(result: contractor);
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
