import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class AssignedPropertyItem {
  final String id;
  final String title;
  final String addressAndUnits;
  final String status;
  final String? photoUrl;
  final String? landlordName;
  final int activeJobsCount;
  final int totalJobsCount;

  AssignedPropertyItem({
    required this.id,
    required this.title,
    required this.addressAndUnits,
    required this.status,
    this.photoUrl,
    this.landlordName,
    this.activeJobsCount = 0,
    this.totalJobsCount = 0,
  });
}

class AssignedPropertiesController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<AssignedPropertyItem> properties = <AssignedPropertyItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAssignedProperties();
  }

  Future<void> fetchAssignedProperties() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorAssignedProperties,
      );

      appLog("Contractor Assigned Properties Response: $response");

      if (response != null && response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        properties.value = data.map((json) {
          final Map<String, dynamic> item = json as Map<String, dynamic>;

          final String propName = item['propertyName']?.toString() ?? 'Property';

          String addressUnits = item['subtitle']?.toString() ?? '';
          if (addressUnits.isEmpty) {
            final street = item['streetAddress']?.toString() ?? '';
            final postCode = item['postCode']?.toString() ?? '';
            final unitLabel = item['unitLabel']?.toString() ?? '';
            final addrStr = [street, postCode].where((e) => e.isNotEmpty).join(', ');
            addressUnits = [addrStr, unitLabel].where((e) => e.isNotEmpty).join(' · ');
          }

          final String statusStr = item['statusBadge']?.toString() ??
              _capitalize(item['authorizationStatus']?.toString() ?? 'Authorized');

          String? photo;
          if (item['propertyPhotos'] != null && item['propertyPhotos'] is List) {
            final List photosList = item['propertyPhotos'];
            if (photosList.isNotEmpty && photosList.first != null && photosList.first.toString().isNotEmpty) {
              photo = AppApiUrl.resolveImageUrl(photosList.first.toString());
            }
          }

          final landlordObj = item['landlord'] as Map<String, dynamic>?;
          final String? landlordNameVal = landlordObj?['name']?.toString();

          final int activeJobs = int.tryParse(item['activeJobsCount']?.toString() ?? '0') ?? 0;
          final int totalJobs = int.tryParse(item['totalJobsCount']?.toString() ?? '0') ?? 0;

          return AssignedPropertyItem(
            id: item['_id']?.toString() ?? item['id']?.toString() ?? '',
            title: propName,
            addressAndUnits: addressUnits,
            status: statusStr,
            photoUrl: photo,
            landlordName: landlordNameVal,
            activeJobsCount: activeJobs,
            totalJobsCount: totalJobs,
          );
        }).toList();
      }
    } catch (e) {
      errorLog('fetchAssignedProperties error', e);
    } finally {
      isLoading.value = false;
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }
}
