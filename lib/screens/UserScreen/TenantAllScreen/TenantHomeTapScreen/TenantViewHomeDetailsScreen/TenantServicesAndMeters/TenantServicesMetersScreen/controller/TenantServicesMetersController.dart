import 'package:flutter/material.dart';
import 'package:imusa04_landlord_app/service/bin/bin_collection_api.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/model/bin_schedule_model.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class ServiceMeterDetailRowModel {
  final String label;
  final String value;

  const ServiceMeterDetailRowModel({
    required this.label,
    required this.value,
  });
}

class ServiceMeterCategoryModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String cardImageUrl;
  final String detailImageUrl;
  final List<ServiceMeterDetailRowModel> details;

  const ServiceMeterCategoryModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.cardImageUrl,
    required this.detailImageUrl,
    required this.details,
  });
}

class TenantServicesMetersController extends GetxController {
  final isLoading = false.obs;
  final RxString flatId = ''.obs;
  final RxString propertyId = ''.obs;

  final RxList<ServiceMeterCategoryModel> categories = <ServiceMeterCategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Map) {
      final args = Get.arguments as Map;
      propertyId.value = args['propertyId']?.toString() ?? '';
      flatId.value = args['flatId']?.toString() ?? '';
    } else if (Get.arguments is String) {
      flatId.value = Get.arguments.toString();
    }

    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      // Fail-safe: if flatId or propertyId is empty, fetch tenancy info first
      if (flatId.value.isEmpty || propertyId.value.isEmpty) {
        final tenancyResp = await ApiServices.instance.getServices(
          AppApiUrl.instance.tenantMyTenancy,
        );
        if (tenancyResp != null && tenancyResp['success'] == true) {
          final data = tenancyResp['data'] as Map<String, dynamic>?;
          if (data != null) {
            if (propertyId.value.isEmpty) {
              final prop = data['property'];
              if (prop is Map) {
                propertyId.value = prop['_id']?.toString() ?? '';
              } else if (prop != null) {
                propertyId.value = prop.toString();
              }
            }
            if (flatId.value.isEmpty) {
              final flt = data['flat'];
              if (flt is Map) {
                flatId.value = flt['_id']?.toString() ?? '';
              } else if (flt != null) {
                flatId.value = flt.toString();
              }
            }
          }
        }
      }

      await fetchServicesAndMeters();
    } catch (e) {
      errorLog("loadData", e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchServicesAndMeters() async {
    try {
      final List<Future> futures = [];
      if (flatId.value.isNotEmpty) {
        futures.add(ApiServices.instance.getServices(AppApiUrl.instance.flatUtilities(flatId.value)));
      } else {
        futures.add(Future.value(null));
      }

      if (propertyId.value.isNotEmpty) {
        futures.add(ApiServices.instance.getServices(AppApiUrl.instance.propertyCouncilAndParking(propertyId.value)));
      } else {
        futures.add(Future.value(null));
      }

      // Bins come from /bin-collections (not the old council.bins text).
      futures.add(propertyId.value.isNotEmpty
          ? BinCollectionApi.fetch(propertyId.value)
          : Future.value(null));

      final results = await Future.wait(futures);
      final utilitiesResp = results[0];
      final councilParkingResp = results[1];
      final bins = results[2] as List<BinScheduleModel>?;
      final configuredBins = (bins ?? const <BinScheduleModel>[])
          .where((b) => b.isConfigured)
          .map((b) => '${b.type.label}: ${b.frequency} · ${b.day}')
          .join('\n');

      final List<ServiceMeterCategoryModel> list = [];

      // 1. Parse utilities (Gas, Electricity, Water, Wifi)
      if (utilitiesResp != null && utilitiesResp['success'] == true) {
        final data = utilitiesResp['data'] as Map<String, dynamic>?;
        if (data != null) {
          // Gas
          final gas = data['gas'] as Map<String, dynamic>?;
          if (gas != null) {
            final photo = AppApiUrl.resolveImageUrl(gas['meterPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'gas',
              title: ConstString.gasLabel,
              subtitle: '${gas['supplier'] ?? 'British Gas'} (Location: ${gas['location'] ?? ''})',
              icon: Icons.local_fire_department_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: gas['supplier']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.mprnLabel, value: gas['mprn']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.locationLabel, value: gas['location']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.shutOffLabel, value: gas['shutOff']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: gas['helpline']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: gas['notes']?.toString() ?? '-'),
              ],
            ));
          }

          // Electricity
          final elec = data['electricity'] as Map<String, dynamic>?;
          if (elec != null) {
            final photo = AppApiUrl.resolveImageUrl(elec['meterPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'electricity',
              title: ConstString.electricityLabel,
              subtitle: '${elec['supplier'] ?? 'Electricity'} (MPRN: ${elec['mprn'] ?? ''})',
              icon: Icons.bolt_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: elec['supplier']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.mprnLabel, value: elec['mprn']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.locationLabel, value: elec['location']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: 'Consumer unit', value: elec['consumerUnit']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: elec['helpline']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: elec['notes']?.toString() ?? '-'),
              ],
            ));
          }

          // Water
          final water = data['water'] as Map<String, dynamic>?;
          if (water != null) {
            final photo = AppApiUrl.resolveImageUrl(water['meterPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'water',
              title: ConstString.waterLabel,
              subtitle: '${water['supplier'] ?? 'Water'} (Meter: ${water['meterNumber'] ?? ''})',
              icon: Icons.water_drop_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: water['supplier']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.accountMeterLabel, value: water['meterNumber']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.stopcockLabel, value: water['stopcock']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.streetValveLabel, value: water['streetValve']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: water['helpline']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: water['notes']?.toString() ?? '-'),
              ],
            ));
          }

          // Wi-Fi
          final wifi = data['wifi'] as Map<String, dynamic>?;
          if (wifi != null) {
            final photo = AppApiUrl.resolveImageUrl(wifi['routerPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'wifi',
              title: ConstString.wifiLabel,
              subtitle: '${wifi['provider'] ?? 'Wi-Fi'} (${wifi['network'] ?? ''})',
              icon: Icons.wifi_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.providerLabel, value: wifi['provider']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.networkLabel, value: wifi['network']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.passwordLabel, value: wifi['password']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.routerLabel, value: wifi['router']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.supportLabel, value: wifi['supportNumber']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.speedNotesLabel, value: wifi['notes']?.toString() ?? '-'),
              ],
            ));
          }
        }
      }

      // 2. Parse council & parking
      if (councilParkingResp != null && councilParkingResp['success'] == true) {
        final data = councilParkingResp['data'] as Map<String, dynamic>?;
        if (data != null) {
          // Council
          final council = data['council'] as Map<String, dynamic>?;
          if (council != null) {
            final photo = AppApiUrl.resolveImageUrl(council['councilPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'council',
              title: ConstString.councilLabel,
              subtitle: 'Tax Band ${council['taxBand'] ?? ''} · ${council['authority'] ?? ''}',
              icon: Icons.account_balance_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.authorityLabel, value: council['authority']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.taxBandLabel, value: council['taxBand']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.reference, value: council['reference']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.binsLabel, value: configuredBins.isNotEmpty ? configuredBins : '-'),
                ServiceMeterDetailRowModel(label: ConstString.contactLabel, value: council['contact']?.toString() ?? '-'),
              ],
            ));
          }

          // Parking
          final parking = data['parking'] as Map<String, dynamic>?;
          if (parking != null) {
            final photo = AppApiUrl.resolveImageUrl(parking['parkingPhoto']?.toString());
            list.add(ServiceMeterCategoryModel(
              id: 'parking',
              title: ConstString.parkingLabel,
              subtitle: '${parking['parkingType'] ?? 'Parking'} · ${parking['allocatedCount'] ?? 0} Bay(s)',
              icon: Icons.directions_car_rounded,
              cardImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              detailImageUrl: photo.isNotEmpty ? photo : 'assets/images/home_screen_property.png',
              details: [
                ServiceMeterDetailRowModel(label: ConstString.type, value: parking['parkingType']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.spacesBaysLabel, value: parking['space']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.permitLabel, value: parking['permit']?.toString() ?? '-'),
                ServiceMeterDetailRowModel(label: ConstString.allocatedCountLabel, value: '${parking['allocatedCount'] ?? 0} space(s)'),
                ServiceMeterDetailRowModel(label: ConstString.accessNotesLabel, value: parking['notes']?.toString() ?? '-'),
              ],
            ));
          }
        }
      }

      categories.value = list;
    } catch (e) {
      errorLog("fetchServicesAndMeters", e);
    }
  }

  void onCategoryTap(ServiceMeterCategoryModel category) {
    Get.toNamed(
      AppRoutes.tenantServicesMetersDetailsScreen,
      arguments: category,
    );
  }
}
