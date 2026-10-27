import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';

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
  final RxList<ServiceMeterCategoryModel> categories = <ServiceMeterCategoryModel>[
    const ServiceMeterCategoryModel(
      id: 'gas',
      title: ConstString.gasLabel,
      subtitle: 'British Gas (Smart Meter: 489201) · MPRN 84920173',
      icon: Icons.local_fire_department_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: 'British Gas'),
        ServiceMeterDetailRowModel(label: ConstString.mprnLabel, value: '489201'),
        ServiceMeterDetailRowModel(label: ConstString.locationLabel, value: 'Cupboard under the stairs'),
        ServiceMeterDetailRowModel(label: ConstString.shutOffLabel, value: 'Lever beside meter'),
        ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: '0800 111 999'),
        ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: 'Fixed rate until 2026'),
      ],
    ),
    const ServiceMeterCategoryModel(
      id: 'electricity',
      title: ConstString.electricityLabel,
      subtitle: 'Octopus Energy (MPAN: 120002948192)',
      icon: Icons.bolt_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: 'Octopus Energy'),
        ServiceMeterDetailRowModel(label: ConstString.mpanLabel, value: '120002948192'),
        ServiceMeterDetailRowModel(label: ConstString.locationLabel, value: 'Basement intake cupboard'),
        ServiceMeterDetailRowModel(label: 'Consumer unit', value: 'Hallway cupboard · main RCD'),
        ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: '0808 164 1088'),
        ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: 'Agile eco tariff'),
      ],
    ),
    const ServiceMeterCategoryModel(
      id: 'water',
      title: ConstString.waterLabel,
      subtitle: 'Thames Water (Account: 902184) · Meter WTR-99402',
      icon: Icons.water_drop_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.supplierLabel, value: 'Thames Water'),
        ServiceMeterDetailRowModel(label: ConstString.accountMeterLabel, value: '902184'),
        ServiceMeterDetailRowModel(label: ConstString.stopcockLabel, value: 'Under kitchen sink'),
        ServiceMeterDetailRowModel(label: ConstString.streetValveLabel, value: 'Pavement outside front boundary'),
        ServiceMeterDetailRowModel(label: ConstString.helplineLabel, value: '0800 316 9800'),
        ServiceMeterDetailRowModel(label: ConstString.tariffNotesLabel, value: 'Unmetered flat rate'),
      ],
    ),
    const ServiceMeterCategoryModel(
      id: 'wifi',
      title: ConstString.wifiLabel,
      subtitle: 'BT Full Fibre 500 · 900 Mbps',
      icon: Icons.wifi_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.providerLabel, value: 'BT Full Fibre 500'),
        ServiceMeterDetailRowModel(label: ConstString.networkLabel, value: 'BT-HQ-Building-5G'),
        ServiceMeterDetailRowModel(label: ConstString.passwordLabel, value: 'FastSecure2025!'),
        ServiceMeterDetailRowModel(label: ConstString.routerLabel, value: 'Hallway cupboard, ground floor'),
        ServiceMeterDetailRowModel(label: ConstString.supportLabel, value: '0800 800 150'),
        ServiceMeterDetailRowModel(label: ConstString.speedNotesLabel, value: 'Full fibre · 900 Mbps'),
      ],
    ),
    const ServiceMeterCategoryModel(
      id: 'council',
      title: ConstString.councilLabel,
      subtitle: 'Band Band D · Westminster City Council',
      icon: Icons.account_balance_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.authorityLabel, value: 'Westminster City Council'),
        ServiceMeterDetailRowModel(label: ConstString.taxBandLabel, value: 'Band D'),
        ServiceMeterDetailRowModel(label: ConstString.reference, value: 'WCC-8941029'),
        ServiceMeterDetailRowModel(label: ConstString.binsLabel, value: 'Waste Tue · Recycling Fri'),
        ServiceMeterDetailRowModel(label: ConstString.contactLabel, value: '020 7641 6000'),
      ],
    ),
    const ServiceMeterCategoryModel(
      id: 'parking',
      title: ConstString.parkingLabel,
      subtitle: 'Secure underground · 4 Allocated Bay(s)',
      icon: Icons.directions_car_rounded,
      cardImageUrl: 'assets/images/home_screen_property.png',
      detailImageUrl: 'assets/images/home_screen_property.png',
      details: [
        ServiceMeterDetailRowModel(label: ConstString.type, value: 'Secure underground'),
        ServiceMeterDetailRowModel(label: ConstString.spacesBaysLabel, value: 'Bays 1 to 4'),
        ServiceMeterDetailRowModel(label: ConstString.permitLabel, value: 'PL-BAY-01 to 04'),
        ServiceMeterDetailRowModel(label: ConstString.allocatedCountLabel, value: '4 space(s)'),
        ServiceMeterDetailRowModel(label: ConstString.accessNotesLabel, value: 'Automated fob gate, EV charge points'),
      ],
    ),
  ].obs;

  void onCategoryTap(ServiceMeterCategoryModel category) {
    Get.toNamed(
      AppRoutes.tenantServicesMetersDetailsScreen,
      arguments: category,
    );
  }
}
