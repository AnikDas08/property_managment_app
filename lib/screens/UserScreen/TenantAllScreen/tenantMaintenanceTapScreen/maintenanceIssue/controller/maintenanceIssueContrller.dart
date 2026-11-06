import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_color.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/contractor_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_issue_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/model/maintenance_property_model.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceTapScreen/controller/mantenanceTapController.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';
import 'package:imusa04_landlord_app/widget/CustomTextFormField/custom_text_form_field.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../widget/text/custom_text.dart';

class MaintenanceIssueContrller extends GetxController {
  final isLoading = false.obs;
  final RxString issueId = ''.obs;
  late Rx<MaintenanceIssueModel> issue;

  final RxList<ContractorModel> suggestedContractors = <ContractorModel>[].obs;
  final RxList<ContractorModel> allContractors = <ContractorModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      if (Get.arguments is String) {
        issueId.value = Get.arguments as String;
      } else if (Get.arguments is MaintenanceIssueModel) {
        issueId.value = (Get.arguments as MaintenanceIssueModel).id;
      }
    }

    // Default fallback issue
    issue = MaintenanceIssueModel(
      id: '1',
      refCode: '#REQ',
      title: 'Loading issue...',
      description: '',
      propertyName: '',
      unitLabel: '',
      tenantName: '',
      tenantPhone: '',
      issueType: const IssueTypeModel(
        id: 'general',
        label: 'General',
        color: ConstColor.primaryColor,
        bg: Color(0xFFEFF6FF),
      ),
      priority: IssuePriority.medium,
      status: IssueStatus.open,
      photoUrls: ['assets/images/home_screen_property.png'],
      videoCount: 0,
      reportedAgoLabel: '',
      tenantPays: false,
      isTenantReported: true,
    ).obs;

    if (issueId.value.isNotEmpty) {
      fetchIssueDetails(issueId.value);
    }
  }

  Future<void> fetchIssueDetails(String id) async {
    isLoading.value = true;
    try {
      final futures = [
        ApiServices.instance.getServices(AppApiUrl.instance.maintenanceById(id)),
        ApiServices.instance.getServices(AppApiUrl.instance.maintenanceSuggestedContractors(id)),
      ];

      final results = await Future.wait(futures);
      final issueResp = results[0];
      final contractorsResp = results[1];

      // 1. Parse issue detail
      if (issueResp != null && issueResp['success'] == true) {
        final json = issueResp['data'] as Map<String, dynamic>?;
        if (json != null) {
          final issueIdVal = json['_id']?.toString() ?? json['id']?.toString() ?? '';
          final refCode = json['jobId']?.toString() ?? '#REQ';
          final title = json['issueTitle']?.toString() ?? 'Maintenance Issue';
          final description = json['description']?.toString() ?? '';

          String propertyName = '';
          if (json['property'] is Map) {
            propertyName = json['property']['propertyName']?.toString() ?? '';
          }
          String unitLabel = '';
          if (json['flat'] is Map) {
            unitLabel = json['flat']['unitName']?.toString() ?? '';
          }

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

          String typeName = 'General';
          if (json['issueType'] is Map) {
            typeName = json['issueType']['name']?.toString() ?? 'General';
          }

          final priorityStr = json['priority']?.toString().toLowerCase() ?? 'medium';
          IssuePriority priority = IssuePriority.medium;
          if (priorityStr == 'urgent') {
            priority = IssuePriority.urgent;
          } else if (priorityStr == 'high') {
            priority = IssuePriority.high;
          } else if (priorityStr == 'low') {
            priority = IssuePriority.low;
          }

          final statusStr = json['status']?.toString().toLowerCase() ?? 'pending';
          IssueStatus status = IssueStatus.open;
          if (statusStr == 'assigned') status = IssueStatus.assigned;
          else if (statusStr == 'in_progress' || statusStr == 'inprogress') status = IssueStatus.inProgress;
          else if (statusStr == 'done' || statusStr == 'completed') status = IssueStatus.done;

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

          issue.value = MaintenanceIssueModel(
            id: issueIdVal,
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
            isTenantReported: true,
          );
        }
      }

      // 2. Parse contractors using ContractorModel.fromJson
      if (contractorsResp != null && contractorsResp['success'] == true) {
        final cData = contractorsResp['data'] as Map<String, dynamic>?;
        if (cData != null) {
          final allList = cData['allContractors'] as List<dynamic>? ?? cData['suggested'] as List<dynamic>? ?? [];
          final mappedContractors = allList.map((c) {
            return ContractorModel.fromJson(c as Map<String, dynamic>);
          }).toList();

          allContractors.value = mappedContractors;
          suggestedContractors.value = mappedContractors;
        }
      }
    } catch (e) {
      errorLog("fetchIssueDetails", e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void assignContractor(ContractorModel contractor) {
    issue.value = issue.value.copyWith(
      status: IssueStatus.assigned,
      assignedContractor: contractor,
      visitLabel: 'Assigned successfully',
    );
    issue.refresh();
  }

  void showCancelDialog() {
    final TextEditingController reasonController = TextEditingController();
    final isCancelling = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                title: 'Cancel Maintenance Issue',
                textSize: 16.sp,
                fontWeight: FontWeight.w700,
                textColor: ConstColor.titleColor,
              ),
              SizedBox(height: 6.h),
              CustomText(
                title: 'Please enter cancellation reason:',
                textSize: 12.sp,
                fontWeight: FontWeight.w400,
                textColor: ConstColor.bodyColor,
              ),
              SizedBox(height: 14.h),
              CustomTextFormField(
                hintText: CustomText(
                  title: 'Enter cancellation reason...',
                  textSize: 13.sp,
                  textColor: ConstColor.bodyColor,
                ),
                textController: reasonController,
                maxLine: 3,
                backgroundColor: const Color(0xFFF8FAFC),
                borderRadius: 12,
              ),
              SizedBox(height: 20.h),
              Obx(() {
                final loading = isCancelling.value;
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: loading ? null : () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: CustomText(
                          title: 'Close',
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: ConstColor.titleColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: loading
                            ? null
                            : () async {
                                final reason = reasonController.text.trim();
                                if (reason.isEmpty) {
                                  AppSnackBar.error('Please enter cancellation reason');
                                  return;
                                }

                                isCancelling.value = true;
                                try {
                                  final response = await ApiServices.instance.postServices(
                                    url: AppApiUrl.instance.maintenanceCancel(issueId.value),
                                    body: {
                                      'cancellationReason': reason,
                                    },
                                  );

                                  if (response != null && response['success'] == true) {
                                    final msg = response['message']?.toString() ??
                                        'Maintenance issue cancelled successfully';

                                    if (Get.isRegistered<MantenanceTapController>()) {
                                      Get.find<MantenanceTapController>().fetchMaintenanceIssues();
                                    }

                                    Get.back(); // Close dialog
                                    Get.back(); // Return to MaintenanceTapScreen
                                    AppSnackBar.success(msg);
                                  }
                                } catch (e) {
                                  errorLog('cancelIssue', e);
                                  AppSnackBar.error('Failed to cancel maintenance issue');
                                } finally {
                                  isCancelling.value = false;
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: ConstColor.errorColor,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: loading
                            ? SizedBox(
                                width: 18.r,
                                height: 18.r,
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : CustomText(
                                title: 'Cancel Issue',
                                textSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                textColor: Colors.white,
                              ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void showCancelBottomSheet() => showCancelDialog();
}
