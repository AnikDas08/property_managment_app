import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class MantenanceTapController extends GetxController {
  final isLoading = false.obs;
  final RxList<MaintenanceIssueModel> issues = <MaintenanceIssueModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMaintenanceIssues();
  }

  Future<void> fetchMaintenanceIssues() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.maintenance,
      );

      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null) {
          issues.value = dataList.map((json) {
            final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
            final refCode = json['jobId']?.toString() ?? '#REQ';
            final title = json['issueTitle']?.toString() ?? 'Maintenance Issue';
            final description = json['description']?.toString() ?? '';

            // Property & Unit
            String propertyName = '';
            if (json['property'] is Map) {
              propertyName = json['property']['propertyName']?.toString() ?? '';
            }
            String unitLabel = '';
            if (json['flat'] is Map) {
              unitLabel = json['flat']['unitName']?.toString() ?? '';
            }

            // Tenant
            String tenantName = '';
            String tenantPhone = '';
            String? tenantImage;
            if (json['requestedBy'] is Map) {
              tenantName = json['requestedBy']['name']?.toString() ?? '';
              tenantPhone = json['requestedBy']['phone']?.toString() ?? '';
              final pImg = json['requestedBy']['profileImage']?.toString();
              if (pImg != null && pImg.isNotEmpty) {
                tenantImage = AppApiUrl.resolveImageUrl(pImg);
              }
            }
            if ((tenantImage == null || tenantImage.isEmpty) && json['tenant'] is Map) {
              if (tenantName.isEmpty) {
                tenantName = json['tenant']['name']?.toString() ?? '';
              }
              final pImg = json['tenant']['profileImage']?.toString();
              if (pImg != null && pImg.isNotEmpty) {
                tenantImage = AppApiUrl.resolveImageUrl(pImg);
              }
            }

            // Issue Type
            String typeName = 'General';
            if (json['issueType'] is Map) {
              typeName = json['issueType']['name']?.toString() ?? 'General';
            }

            // Priority
            final priorityStr = json['priority']?.toString().toLowerCase() ?? 'medium';
            IssuePriority priority = IssuePriority.medium;
            if (priorityStr == 'urgent') priority = IssuePriority.urgent;
            else if (priorityStr == 'high') priority = IssuePriority.high;
            else if (priorityStr == 'low') priority = IssuePriority.low;

            // Status
            final statusStr = json['status']?.toString().toLowerCase() ?? 'pending';
            IssueStatus status = IssueStatus.open;
            if (statusStr == 'assigned') status = IssueStatus.assigned;
            else if (statusStr == 'in_progress' || statusStr == 'inprogress') status = IssueStatus.inProgress;
            else if (statusStr == 'done' || statusStr == 'completed') status = IssueStatus.done;

            // Photos
            final List<String> photoUrls = [];
            final attachments = json['attachments'] as List<dynamic>?;
            if (attachments != null) {
              for (final att in attachments) {
                final resolved = AppApiUrl.resolveImageUrl(att.toString());
                if (resolved.isNotEmpty && !photoUrls.contains(resolved)) {
                  photoUrls.add(resolved);
                }
              }
            }
            if (photoUrls.isEmpty && json['flat'] is Map) {
              final fPhotos = json['flat']['flatPhotos'] as List<dynamic>?;
              if (fPhotos != null) {
                for (final f in fPhotos) {
                  final resolved = AppApiUrl.resolveImageUrl(f.toString());
                  if (resolved.isNotEmpty && !photoUrls.contains(resolved)) {
                    photoUrls.add(resolved);
                  }
                }
              }
            }
            if (photoUrls.isEmpty && json['property'] is Map) {
              final pPhotos = json['property']['propertyPhotos'] as List<dynamic>?;
              if (pPhotos != null) {
                for (final p in pPhotos) {
                  final resolved = AppApiUrl.resolveImageUrl(p.toString());
                  if (resolved.isNotEmpty && !photoUrls.contains(resolved)) {
                    photoUrls.add(resolved);
                  }
                }
              }
            }

            final timeAgo = json['timeAgo']?.toString() ?? 'Recently';
            final tenantPays = json['paidBy']?.toString() == 'tenant';

            return MaintenanceIssueModel(
              id: id,
              refCode: refCode,
              title: title,
              description: description,
              propertyName: propertyName,
              unitLabel: unitLabel,
              tenantName: tenantName,
              tenantPhone: tenantPhone,
              tenantImage: tenantImage,
              issueType: IssueTypeModel(
                id: typeName.toLowerCase(),
                label: typeName,
                color: ConstColor.primaryColor,
                bg: const Color(0xFFEFF6FF),
              ),
              priority: priority,
              status: status,
              photoUrls: photoUrls.isNotEmpty ? photoUrls : ['assets/images/home_screen_property.png'],
              videoCount: 0,
              reportedAgoLabel: timeAgo,
              tenantPays: tenantPays,
              isTenantReported: true
            );
          }).toList();
        }
      }
    } catch (e) {
      errorLog("fetchMaintenanceIssues", e);
    } finally {
      isLoading.value = false;
    }
  }

  void onIssueTap(MaintenanceIssueModel issue) {
    Get.toNamed(AppRoutes.tenantMaintenanceIssueScreen, arguments: issue.id);
  }
}
