import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes/app_routes.dart';
import '../../../../service/storage/storage_services.dart';
import '../../../../utils/app_role.dart';
import '../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../Widget/profile_section_card.dart';

class ProfileScreenController extends GetxController {
  // ─── User header (dummy, role-based) ───
  String get userName {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        return "John Smith";
      case AppUserType.tenant:
        return "Sarah Johnson";
      case AppUserType.contractor:
        return "Mike Thompson";
    }
  }

  String get userSubtitle {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        return "Landlord";
      case AppUserType.tenant:
        return "Tenant · Flat 2A";
      case AppUserType.contractor:
        return "Plumber · Plumber Pro Ltd";
    }
  }

  // TODO: replace with the real avatar URL once the user model exists.
  String? get avatarUrl => null;

  // ─── Sections: role-specific block + shared support/legal block ───
  List<ProfileSectionModel> get sections => [
    ProfileSectionModel(items: _roleItems),
    ProfileSectionModel(items: _supportItems),
  ];

  List<ProfileMenuItemModel> get _roleItems {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        return [
          _item(Icons.person_outline_rounded, "Personal information",route: AppRoutes.personalInformationScreen),
          _item(Icons.notifications_none_rounded, "Notification Settings", route: AppRoutes.notificationSettingsScreen),
          _item(Icons.vpn_key_outlined, "Change Password", route: AppRoutes.changePasswordScreen),
          _item(Icons.credit_card_outlined, "Transaction History", route: AppRoutes.landlordTransactionHistoryScreen),
          _item(Icons.diamond_outlined, "Subscription", route: AppRoutes.landlordSubscriptionScreen),
        ];
      case AppUserType.tenant:
        return [
          _item(Icons.person_outline_rounded, "Personal Information",route: AppRoutes.personalInformationScreen),
          _item(Icons.home_outlined, "My Tenancy"),
          _item(Icons.credit_card_outlined, "Transaction History"),
          _item(Icons.notifications_none_rounded, "Notification Settings", route: AppRoutes.notificationSettingsScreen),
          _item(Icons.vpn_key_outlined, "Change Password", route: AppRoutes.changePasswordScreen),
        ];
      case AppUserType.contractor:
        return [
          _item(Icons.person_outline_rounded, "Personal Information",route: AppRoutes.personalInformationScreen),
          _item(Icons.apartment_outlined, "Assigned Properties", route: AppRoutes.assignedPropertiesScreen),
          _item(Icons.shield_outlined, "Certificates", route: AppRoutes.certificatesScreen),
          _item(Icons.credit_card_outlined, "Earnings & Payouts", route: AppRoutes.earningsPayoutsScreen),
          _item(Icons.star_border_rounded, "Reviews & Ratings", route: AppRoutes.reviewsScreen),
          _item(Icons.notifications_none_rounded, "Notification Settings", route: AppRoutes.notificationSettingsScreen),
          _item(Icons.vpn_key_outlined, "Change Password", route: AppRoutes.changePasswordScreen),
        ];
    }
  }

  List<ProfileMenuItemModel> get _supportItems => [
    _item(Icons.help_outline_rounded, "Help & Support", route: AppRoutes.helpSupportScreen),
    _item(Icons.info_outline_rounded, selectedUserRole == AppUserType.landlord ? "About" : "About Landlord HQ", route: AppRoutes.aboutScreen),
    _item(Icons.shield_outlined, "Privacy Policy", route: AppRoutes.privacyPolicyScreen),
    _item(Icons.description_outlined, "Terms & Conditions", route: AppRoutes.termsConditionsScreen),
  ];

  // Every tile is a placeholder until its screen exists.
  // To wire one up, pass `onTap: () => Get.toNamed(AppRoutes.xyz)` here.
  ProfileMenuItemModel _item(IconData icon, String title, {String? route, Object? arguments}) {
    return ProfileMenuItemModel(
      icon: icon,
      title: title,
      onTap: () => route == null
          ? _comingSoon(title)
          : Get.toNamed(route, arguments: arguments),
    );
  }

  void _comingSoon(String label) => AppSnackBar.message("$label — coming soon");

  Future<void> onLogOut() async {
    await StorageServices.instance.logout();
    Get.offAllNamed(AppRoutes.onboardingScreen);
  }
}


