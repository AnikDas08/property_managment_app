import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:imusa04_landlord_app/screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/home_screen.dart';
import '../../../../constant/const_icons.dart';
import '../../../../utils/app_role.dart';
import '../../../../utils/log_print.dart';
import '../../../UserScreen/ContrutorAllScreen/ContrutorHomeTapScreen/ContractorHomeTap/contractorHomeTapScreen.dart';
import '../../../UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/contrutorJobTapScreen.dart';
import '../../../UserScreen/LandlordAllScreen/PropertiesAllScreen/Properties/properties_list_screen.dart';
import '../../../UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantMainHomeScreen/tenantMainHomeScreen.dart';
import '../../../UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceTapScreen/maintenanceTapScreen.dart';
import '../../MessagesScreen/MessagesListScreen/Controller/messages_list_screen_controller.dart';
import '../../MessagesScreen/MessagesListScreen/messages_screen.dart';
import '../../ProfileAllScreen/profile_screen.dart';

class NavbarController extends GetxController {
  List<String> icons = [];
  List<String> labels = [];
  List<Widget> pages = [];

  RxInt selectedIndex = 0.obs;

  void onTapValueChange(int index) {
    try {
      selectedIndex.value = index;
      update();
      // Refresh chat list when Messages tab is opened.
      if (index < labels.length && labels[index] == 'Messages') {
        if (Get.isRegistered<MessagesListScreenController>()) {
          Get.find<MessagesListScreenController>().fetchChats();
        }
      }
    } catch (e) {
      errorLog("onTapValueChange", e);
    }
  }

  void onAppInitial() {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        labels = const ['Home', 'Properties', 'Messages', 'Profile'];
        icons = const [
          ConstIcons.homeTabIcon,
          ConstIcons.propertiesTabIcon,
          ConstIcons.messagesTabIcon,
          ConstIcons.profileTabIcon,
        ];
        pages = const [
          HomeScreen(),
          PropertiesListScreen(),
          MessagesListScreen(),
          ProfileScreen(),
        ];
        break;

      case AppUserType.tenant:
        labels = const ['Home', 'Maintenance', 'Messages', 'Profile'];
        icons = const [
          ConstIcons.homeTabIcon,
          ConstIcons.issuesTabIcon,
          ConstIcons.messagesTabIcon,
          ConstIcons.profileTabIcon,
        ];
        pages = const [
          TenantMainHomeScreen(),
          MaintenanceTapScreen(),
          MessagesListScreen(),
          ProfileScreen(),
        ];
        break;

      case AppUserType.contractor:
        labels = const ['Home', 'Jobs', 'Messages', 'Profile'];
        icons = const [
          ConstIcons.homeTabIcon,
          ConstIcons.jobsTabIcon,
          ConstIcons.messagesTabIcon,
          ConstIcons.profileTabIcon,
        ];
        pages = const [
          ContractorHomeTapScreen(),
          ContrutorJobTapScreen(),
          MessagesListScreen(),
          ProfileScreen(),
        ];
        break;
    }

    update();
  }

  @override
  void onInit() {
    onAppInitial();
    if (Get.arguments != null && Get.arguments is int) {
      selectedIndex.value = Get.arguments as int;
    }
    super.onInit();
  }
}