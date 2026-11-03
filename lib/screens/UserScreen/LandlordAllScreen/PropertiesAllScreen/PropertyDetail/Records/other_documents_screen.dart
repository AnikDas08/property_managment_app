// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/other_documents_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'certificate_list_screen.dart';
import 'controller/records_controller.dart';
import 'model/records_model.dart';

class OtherDocumentsScreen extends StatelessWidget {
  const OtherDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RecordsController>(tag: 'records');
    if (controller.selectedComplianceType.value != ComplianceType.otherDocuments) {
      controller.selectedComplianceType.value = ComplianceType.otherDocuments;
      controller.fetchComplianceByType(ComplianceType.otherDocuments);
    }
    return const CertificateListScreen();
  }
}
