import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/records_controller.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/model/records_model.dart';
import '../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/widget/nav_list_tile.dart';

/// Tenant → View Home Details → Compliance.
/// Read-only list of the property's compliance types. Reuses the landlord
/// RecordsController (tagged) only for GET + parsing + viewing documents.
class TenantComplianceScreen extends StatefulWidget {
  const TenantComplianceScreen({super.key});

  static const controllerTag = 'tenantCompliance';

  static RecordsController get controller =>
      Get.find<RecordsController>(tag: controllerTag);

  @override
  State<TenantComplianceScreen> createState() => _TenantComplianceScreenState();
}

class _TenantComplianceScreenState extends State<TenantComplianceScreen> {
  late final RecordsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      RecordsController(),
      tag: TenantComplianceScreen.controllerTag,
    );
    final propertyId = Get.arguments?.toString() ?? '';
    controller.propertyId = propertyId;
    controller.fetchAllCompliance();
  }

  @override
  void dispose() {
    Get.delete<RecordsController>(tag: TenantComplianceScreen.controllerTag);
    super.dispose();
  }

  void _openType(ComplianceType type) {
    controller.selectedComplianceType.value = type;
    controller.fetchComplianceByType(type);
    Get.toNamed(AppRoutes.tenantComplianceDetailScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: const GlobalAppBar(
        title: ConstString.compliance,
        showBack: true,
      ),
      body: SafeArea(
        child: (controller.currentPropertyId ?? '').isEmpty
            ? Center(
                child: CustomText(
                  title: 'Property not found',
                  textSize: 14.sp,
                  textColor: ConstColor.bodyColor,
                ),
              )
            : RefreshIndicator(
                onRefresh: controller.fetchAllCompliance,
                child: Obx(
                  () => ListView(
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 20.h),
                    // Tenants don't see Landlord Insurance.
                    children: ComplianceType.values
                        .where((t) => t != ComplianceType.landlordInsurance)
                        .map((type) {
                      final certs = controller.certsFor(type);
                      final current = controller.currentCertFor(type);
                      String subtitle = 'No document uploaded';
                      if (current != null) {
                        final exp = current.expiryDateLabel;
                        subtitle = (exp != null && exp.isNotEmpty)
                            ? 'Expires: $exp'
                            : 'Current: ${current.fileName}';
                      } else if (certs.isNotEmpty) {
                        subtitle = '${certs.length} document(s)';
                      }
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: NavListTile(
                          icon: type.icon,
                          iconColor: type.iconColor,
                          iconBg: type.iconColor.withAlpha(30),
                          title: type.label,
                          subtitle: subtitle,
                          onTap: () => _openType(type),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
      ),
    );
  }
}
