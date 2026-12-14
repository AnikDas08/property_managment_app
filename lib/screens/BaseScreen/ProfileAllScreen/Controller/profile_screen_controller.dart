import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../constant/app_api_url.dart';
import '../../../../routes/app_routes/app_routes.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/storage/storage_services.dart';
import '../../../../utils/app_role.dart';
import '../../../../utils/log_print.dart';
import '../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../Widget/profile_section_card.dart';
import '../model/user_profile_model.dart';

class ProfileScreenController extends GetxController {
  final Rx<UserProfileModel?> profile = Rx<UserProfileModel?>(null);
  final RxBool isLoading = false.obs;

  String get userName {
    final apiName = profile.value?.name.trim() ?? '';
    if (apiName.isNotEmpty) return apiName;

    switch (selectedUserRole) {
      case AppUserType.landlord:
        return 'Landlord';
      case AppUserType.tenant:
        return 'Tenant';
      case AppUserType.contractor:
        return 'Contractor';
    }
  }

  String get userSubtitle {
    final apiRole = profile.value?.roleLabel;
    if (apiRole != null && apiRole.isNotEmpty) {
      final email = profile.value?.email.trim() ?? '';
      if (email.isNotEmpty) return '$apiRole · $email';
      return apiRole;
    }

    switch (selectedUserRole) {
      case AppUserType.landlord:
        return 'Landlord';
      case AppUserType.tenant:
        return 'Tenant';
      case AppUserType.contractor:
        return 'Contractor';
    }
  }

  String? get avatarUrl => profile.value?.profileImage;

  List<ProfileSectionModel> get sections => [
        ProfileSectionModel(items: _roleItems),
        ProfileSectionModel(items: _supportItems),
      ];

  List<ProfileMenuItemModel> get _roleItems {
    switch (selectedUserRole) {
      case AppUserType.landlord:
        return [
          _item(
            Icons.person_outline_rounded,
            'Personal information',
            route: AppRoutes.personalInformationScreen,
          ),
          _item(
            Icons.notifications_none_rounded,
            'Notification Settings',
            route: AppRoutes.notificationSettingsScreen,
          ),
          _item(
            Icons.vpn_key_outlined,
            'Change Password',
            route: AppRoutes.changePasswordScreen,
          ),
          _item(
            Icons.credit_card_outlined,
            'Transaction History',
            route: AppRoutes.landlordTransactionHistoryScreen,
          ),
          _item(
            Icons.diamond_outlined,
            'Subscription Package',
            route: AppRoutes.subscriptionPackagesScreen,
          ),
          _item(
            Icons.workspace_premium_outlined,
            'My Subscription',
            route: AppRoutes.landlordSubscriptionScreen,
          ),
        ];
      case AppUserType.tenant:
        return [
          _item(
            Icons.person_outline_rounded,
            'Personal Information',
            route: AppRoutes.personalInformationScreen,
          ),
          // _item(Icons.home_outlined, 'My Tenancy'),
          // _item(Icons.credit_card_outlined, 'Transaction History'),
          _item(
            Icons.notifications_none_rounded,
            'Notification Settings',
            route: AppRoutes.notificationSettingsScreen,
          ),
          _item(
            Icons.vpn_key_outlined,
            'Change Password',
            route: AppRoutes.changePasswordScreen,
          ),
        ];
      case AppUserType.contractor:
        return [
          _item(
            Icons.person_outline_rounded,
            'Personal Information',
            route: AppRoutes.personalInformationScreen,
          ),
          _item(
            Icons.apartment_outlined,
            'Assigned Properties',
            route: AppRoutes.assignedPropertiesScreen,
          ),
          _item(
            Icons.shield_outlined,
            'Certificates',
            route: AppRoutes.certificatesScreen,
          ),
          _item(
            Icons.credit_card_outlined,
            'Earnings & Payouts',
            route: AppRoutes.earningsPayoutsScreen,
          ),
          _item(
            Icons.star_border_rounded,
            'Reviews & Ratings',
            route: AppRoutes.reviewsScreen,
          ),
          _item(
            Icons.notifications_none_rounded,
            'Notification Settings',
            route: AppRoutes.notificationSettingsScreen,
          ),
          _item(
            Icons.vpn_key_outlined,
            'Change Password',
            route: AppRoutes.changePasswordScreen,
          ),
        ];
    }
  }

  List<ProfileMenuItemModel> get _supportItems => [
        _item(
          Icons.help_outline_rounded,
          'Help & Support',
          route: AppRoutes.helpSupportScreen,
        ),
        _item(
          Icons.info_outline_rounded,
          selectedUserRole == AppUserType.landlord
              ? 'About'
              : 'About Landlord HQ',
          route: AppRoutes.aboutScreen,
        ),
        _item(
          Icons.shield_outlined,
          'Privacy Policy',
          route: AppRoutes.privacyPolicyScreen,
        ),
        _item(
          Icons.description_outlined,
          'Terms & Conditions',
          route: AppRoutes.termsConditionsScreen,
        ),
      ];

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.userProfileInfo,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          profile.value = UserProfileModel.fromJson(data);
          update();
        }
      }
    } catch (e) {
      errorLog('fetchProfile', e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  ProfileMenuItemModel _item(
    IconData icon,
    String title, {
    String? route,
    Object? arguments,
  }) {
    return ProfileMenuItemModel(
      icon: icon,
      title: title,
      onTap: () => route == null
          ? _comingSoon(title)
          : Get.toNamed(route, arguments: arguments),
    );
  }

  void _comingSoon(String label) =>
      AppSnackBar.message('$label — coming soon');

  void onLogOut() {
    ConfirmActionDialog.show(
      title: 'Log out',
      message: 'Are you sure you want to log out of your account?',
      confirmLabel: 'Log out',
      onConfirm: () async {
        await StorageServices.instance.logout();
        Get.offAllNamed(AppRoutes.roleSelectScreen);
      },
    );
  }
}
