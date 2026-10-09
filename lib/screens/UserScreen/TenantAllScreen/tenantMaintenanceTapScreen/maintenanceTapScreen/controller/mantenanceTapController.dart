import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';

class MantenanceTapController extends GetxController {
  final RxList<MaintenanceIssueModel> issues = <MaintenanceIssueModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleIssues();
  }

  void _loadSampleIssues() {
    issues.assignAll([
      MaintenanceIssueModel(
        id: '1',
        refCode: '#REQ-009',
        title: 'Bathroom basin cracked',
        description:
            'Crack in the bathroom basin — water pooling on the vanity. Tenant says it worsened overnight.',
        propertyName: '12 Park Lane',
        unitLabel: 'Flat 2A',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        issueType: const IssueTypeModel(
          id: 'plumbing',
          label: 'Plumbing',
          color: ConstColor.primaryColor,
          bg: Color(0xFFEFF6FF),
        ),
        priority: IssuePriority.urgent,
        status: IssueStatus.open,
        photoUrls: [
          'assets/images/home_screen_property.png',
          'assets/images/home_screen_property.png',
        ],
        videoCount: 1,
        reportedAgoLabel: '4h ago',
        tenantPays: true,
        isTenantReported: true,
      ),
      MaintenanceIssueModel(
        id: '2',
        refCode: '#REQ-008',
        title: 'Tap replaced',
        description: 'Kitchen tap leaking from handle joint. Needs washer or head unit replacement.',
        propertyName: '45 Queens Road',
        unitLabel: 'Flat 1A',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        issueType: const IssueTypeModel(
          id: 'plumbing',
          label: 'Plumbing',
          color: ConstColor.primaryColor,
          bg: Color(0xFFEFF6FF),
        ),
        priority: IssuePriority.low,
        status: IssueStatus.inProgress,
        photoUrls: ['assets/images/home_screen_property.png'],
        videoCount: 0,
        reportedAgoLabel: '1w ago',
        tenantPays: false,
        isTenantReported: true,
        assignedContractor: const ContractorModel(
          id: 'c2',
          name: 'Plumber Pro',
          roleLabel: 'Plumber',
          roleColor: ConstColor.primaryColor,
        ),
        visitLabel: 'Visit Mar 10, 10:00 am',
      ),
      MaintenanceIssueModel(
        id: '3',
        refCode: '#REQ-007',
        title: 'Kitchen sink leaking',
        description: 'P-trap drain pipe loose under kitchen sink.',
        propertyName: '12 Park Lane',
        unitLabel: 'Flat 2A',
        tenantName: 'Sarah Johnson',
        tenantPhone: '+44 7700 900456',
        issueType: const IssueTypeModel(
          id: 'plumbing',
          label: 'Plumbing',
          color: ConstColor.primaryColor,
          bg: Color(0xFFEFF6FF),
        ),
        priority: IssuePriority.urgent,
        status: IssueStatus.inProgress,
        photoUrls: ['assets/images/home_screen_property.png'],
        videoCount: 0,
        reportedAgoLabel: '2h ago',
        tenantPays: true,
        isTenantReported: true,
      ),
    ]);
  }

  void onIssueTap(MaintenanceIssueModel issue) {
    Get.toNamed(AppRoutes.tenantMaintenanceIssueScreen, arguments: issue);
  }
}
