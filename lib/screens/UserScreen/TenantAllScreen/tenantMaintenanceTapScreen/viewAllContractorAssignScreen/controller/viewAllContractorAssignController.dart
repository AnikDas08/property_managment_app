import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';

import '../../maintenanceIssue/controller/maintenanceIssueContrller.dart';

class ViewAllContractorAssignController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();
  final RxString searchQuery = ''.obs;
  late MaintenanceIssueModel currentIssue;

  List<ContractorModel> get allContractors {
    if (Get.isRegistered<MaintenanceIssueContrller>()) {
      return Get.find<MaintenanceIssueContrller>().allContractors;
    }
    return [];
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<MaintenanceIssueContrller>()) {
      currentIssue = Get.find<MaintenanceIssueContrller>().issue.value;
    } else {
      currentIssue = const MaintenanceIssueModel(
        id: '1',
        refCode: '#REQ',
        title: 'Issue',
        description: '',
        propertyName: '',
        unitLabel: '',
        tenantName: '',
        tenantPhone: '',
        issueType: IssueTypeModel(
          id: 'general',
          label: 'General',
          color: ConstColor.primaryColor,
          bg: ConstColor.infoBg,
        ),
        priority: IssuePriority.medium,
        status: IssueStatus.open,
        photoUrls: ['assets/images/home_screen_property.png'],
        videoCount: 0,
        reportedAgoLabel: '',
        tenantPays: false,
        isTenantReported: true,
      );
    }

    searchTextController.addListener(() {
      searchQuery.value = searchTextController.text.trim().toLowerCase();
    });
  }

  List<ContractorModel> get filteredContractors {
    final list = allContractors;
    if (searchQuery.value.isEmpty) {
      return list;
    }
    return list.where((contractor) {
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
