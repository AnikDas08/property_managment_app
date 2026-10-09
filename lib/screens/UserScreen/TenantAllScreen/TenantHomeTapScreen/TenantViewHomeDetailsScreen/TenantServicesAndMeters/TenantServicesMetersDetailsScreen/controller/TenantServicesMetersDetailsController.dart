import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';

import '../../TenantServicesMetersScreen/controller/TenantServicesMetersController.dart';

class TenantServicesMetersDetailsController extends GetxController {
  late Rx<ServiceMeterCategoryModel> category;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is ServiceMeterCategoryModel) {
      category = (Get.arguments as ServiceMeterCategoryModel).obs;
    } else {
      category = const ServiceMeterCategoryModel(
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
      ).obs;
    }
  }
}
