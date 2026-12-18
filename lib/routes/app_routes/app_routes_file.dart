import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:imusa04_landlord_app/screens/BaseScreen/NavBar/nav_bar.dart';
import '../../screens/BaseScreen/CommonProfileScreen/PersonalInformation/controller/personalInformationController.dart';
import '../../screens/BaseScreen/CommonProfileScreen/PersonalInformation/personalInformationScreen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContractorDrawerAllScreen/ContractorEmergencyContact/contractorEmergencyContact.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantMainHomeScreen/controller/tenantMainHomeController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantMainHomeScreen/tenantMainHomeScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantReportIssue/controller/tenantReportIssueController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantReportIssue/tenantReportIssueScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantPaymentsScreen/controller/tenantPaymentsController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantPaymentsScreen/tenantPaymentsScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantAnnouncementsScreen/tenantAnnouncementDetails/controller/tenantAnnouncementDetailsController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantAnnouncementsScreen/tenantAnnouncementDetails/tenantAnnouncementDetailsScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantAnnouncementsScreen/tenantAnnouncements/controller/tenantAnnouncementsController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantAnnouncementsScreen/tenantAnnouncements/tenantAnnouncementsScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantActiveTenancy/controller/tenantActiveTenancyController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantActiveTenancy/tenantActiveTenancyScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/tenantGallery/controller/tenantGalleryController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/tenantGallery/tenantGalleryScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantHouserRules/controller/tenantHouserRulesController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantHouserRules/tenantHouserRulesScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantServicesAndMeters/TenantServicesMetersDetailsScreen/TenantServicesMetersDetailsScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantServicesAndMeters/TenantServicesMetersDetailsScreen/controller/TenantServicesMetersDetailsController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantServicesAndMeters/TenantServicesMetersScreen/TenantServicesMetersScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantServicesAndMeters/TenantServicesMetersScreen/controller/TenantServicesMetersController.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantDocuments/controller/tenantDocumentsContrller.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantDocuments/tenantDocumentsScreen.dart';

import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantInventory/TenantInventoryList/tenant_inventory_list_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantInventory/TenantInventoryDetails/tenant_inventory_details_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantSafetyAndAlarms/tenant_safety_and_alarms_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantCompliance/tenant_compliance_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantCompliance/tenant_compliance_detail_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantHomeTapScreen/TenantViewHomeDetailsScreen/TenantBins/tenant_bins_screen.dart';

import '../../screens/UserScreen/TenantAllScreen/TenantDrawerAllScreen/TenantContractorList/tenant_contractor_list_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantDrawerAllScreen/TenantContractorDetails/tenant_contractor_details_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/TenantDrawerAllScreen/TenantEmergencyContact/tenant_emergency_contact_screen.dart';

import '../../screens/UserScreen/ContrutorAllScreen/ContractorDrawerAllScreen/ContractorTenantList/contractor_tenant_list_screen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContractorDrawerAllScreen/ContractorTenantDetails/contractor_tenant_details_screen.dart';

import '../../screens/UserScreen/ContrutorAllScreen/ContrutorHomeTapScreen/ContractorHomeTap/controller/contractorHomeTapController.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorHomeTapScreen/ContractorHomeTap/contractorHomeTapScreen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/controller/contrutorJobTapController.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobTapScreen/contrutorJobTapScreen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/controller/contrutorJobDetailsController.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorJobDetailsScreen/contrutorJobDetailsScreen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorScheduleVisitScreen/controller/contrutorScheduleVisitController.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorScheduleVisitScreen/contrutorScheduleVisitScreen.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorInvoiceSubmissionScreen/controller/contrutorInvoiceSubmissionController.dart';
import '../../screens/UserScreen/ContrutorAllScreen/ContrutorJobTap/ContrutorInvoiceSubmissionScreen/contrutorInvoiceSubmissionScreen.dart';
import '../../screens/BaseScreen/AuthScreen/CreateNewPasswordScreen/create_new_password_screen.dart';
import '../../screens/BaseScreen/AuthScreen/ForgotPasswordScreen/forgot_password_screen.dart';
import '../../screens/BaseScreen/AuthScreen/OtpVerificationScreen/otp_verification_screen.dart';
import '../../screens/BaseScreen/AuthScreen/PasswordUpdatedScreen/password_updated_screen.dart';
import '../../screens/BaseScreen/AuthScreen/SignInScreen/sign_in_screen.dart';
import '../../screens/BaseScreen/AuthScreen/SignUpScreen/sign_up_screen.dart';
import '../../screens/BaseScreen/MessagesScreen/ChatDetailScreen/chat_detail_screen.dart';
import '../../screens/BaseScreen/NotificationScreen/controller/notification_controller.dart';
import '../../screens/BaseScreen/NotificationScreen/notification_screen.dart';
import '../../screens/BaseScreen/OnboardScreen/onboarding_screen.dart';
import '../../screens/BaseScreen/RoleSelectScreen/role_select_screen.dart';
import '../../screens/BaseScreen/SplashScreen/splash_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Contractors/contractor_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Contractors/contractor_reviews_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Contractors/contractors_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Contractors/controller/contractors_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/Contractors/invite_contractor_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/add_smart_reminder_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/controller/smart_reminders_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/smart_reminder_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/SmartReminders/smart_reminders_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/HomeScreen/smart_reminders_view_all_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/TenantsDirectory/controller/tenants_directory_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/DrawerAllScreen/TenantsDirectory/tenants_directory_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/announcement_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/announcement_list_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/controller/announcement_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Announcement/create_announcement_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/add_charge_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/controller/finance_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/finance_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/payment_record_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/payment_reminder_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/payment_success_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/record_payment_details_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/record_payment_select_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/rent_due_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Finance/transaction_history_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/assign_contractor_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/controller/maintenance_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/log_issue_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/maintenance_issue_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/HomeTabAllScreen/Maintenance/maintenance_list_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/Properties/controller/properties_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/Properties/property_form_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/InviteTenant/invite_tenant_step1_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/InviteTenant/invite_tenant_step2_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/InviteTenant/invite_tenant_step3_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/appliances_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/certificate_list_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/compliance_hub_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/conduct_inspection_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/house_rules_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/inspections_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/controller/inventory_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/edit_house_rules_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/gas_certificate_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/bins_schedule_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/house_rules_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/inspection_report_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/inspections_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/inventory_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/other_documents_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/room_items_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/safety_alarms_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/lease_agreement_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/nid_document_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_add_note_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_deposit_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_documents_screen.dart' as landlord_doc;
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_edit_keys_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_keys_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_notes_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_payments_history_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/add_unit_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/controller/unit_detail_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/key_set_form_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/keys_access_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/UnitDetail/unit_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/controller/property_detail_controller.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/floor_plans_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/property_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/property_photos_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/service_detail_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/service_edit_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Info/services_meters_screen.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Tenant/tenant_details_screen.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceIssue/controller/maintenanceIssueContrller.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceIssue/maintenanceIssueScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceTapScreen/controller/mantenanceTapController.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/maintenanceTapScreen/maintenanceTapScreen.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/viewAllContractorAssignScreen/controller/viewAllContractorAssignController.dart';
import '../../screens/UserScreen/TenantAllScreen/tenantMaintenanceTapScreen/viewAllContractorAssignScreen/viewAllContractorAssignScreen.dart';
import '../bindings/authBindings.dart';
import 'app_routes.dart';

import '../../screens/BaseScreen/CommonProfileScreen/ChangePasswordScreen/change_password_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/landlordAllProfileScreen/LandlordSubscription/landlord_subscription_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/landlordAllProfileScreen/LandlordSubscription/subscription_packages_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/landlordAllProfileScreen/LandlordTransactionHistory/landlord_transaction_history_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/NotificationSettings/notification_settings_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/ContractorAllProfileScreen/AssignedProperties/assigned_properties_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/ContractorAllProfileScreen/Certificates/certificates_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/ContractorAllProfileScreen/EarningsPayouts/earnings_payouts_screen.dart';
import '../../screens/UserScreen/ProfileDetailsScreen/ContractorAllProfileScreen/Reviews/reviews_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/AboutScreen/about_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/HelpSupportScreen/contact_support_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/HelpSupportScreen/help_support_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/PrivacyPolicyScreen/privacy_policy_screen.dart';
import '../../screens/BaseScreen/CommonProfileScreen/TermsConditionsScreen/terms_conditions_screen.dart';

List<GetPage> appRouteFile = <GetPage>[
  ////////////Auth Part////////////
  GetPage(name: AppRoutes.splashScreen, page: () => const SplashScreen()),
  GetPage(name: AppRoutes.roleSelectScreen, page: () => RoleSelectScreen()),
  GetPage(
    name: AppRoutes.navBar,
    page: () => NavBar(),
    binding: AuthBindings(),
  ),
  GetPage(
    name: AppRoutes.onboardingScreen,
    page: () => const OnboardingScreen(),
  ),
  GetPage(name: AppRoutes.signInScreen, page: () => const SignInScreen()),
  GetPage(
    name: AppRoutes.forgotPasswordScreen,
    page: () => const ForgotPasswordScreen(),
  ),
  GetPage(
    name: AppRoutes.otpVerificationScreen,
    page: () => const OtpVerificationScreen(),
  ),
  GetPage(
    name: AppRoutes.createNewPasswordScreen,
    page: () => const CreateNewPasswordScreen(),
  ),
  GetPage(
    name: AppRoutes.passwordUpdatedScreen,
    page: () => const PasswordUpdatedScreen(),
  ),


  //======================= Profile =========================
  GetPage(
    name: AppRoutes.personalInformationScreen,
    page: () => const PersonalInformationScreen(),
    binding: BindingsBuilder(
          () => Get.lazyPut(() => PersonalInformationController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.landlordTransactionHistoryScreen,
    page: () => const LandlordTransactionHistoryScreen(),
  ),
  GetPage(
    name: AppRoutes.landlordSubscriptionScreen,
    page: () => const LandlordSubscriptionScreen(),
  ),
  GetPage(
    name: AppRoutes.subscriptionPackagesScreen,
    page: () => const SubscriptionPackagesScreen(),
  ),
  GetPage(
    name: AppRoutes.assignedPropertiesScreen,
    page: () => const AssignedPropertiesScreen(),
  ),
  GetPage(
    name: AppRoutes.certificatesScreen,
    page: () => const CertificatesScreen(),
  ),
  GetPage(
    name: AppRoutes.earningsPayoutsScreen,
    page: () => const EarningsPayoutsScreen(),
  ),
  GetPage(
    name: AppRoutes.reviewsScreen,
    page: () => const ReviewsScreen(),
  ),
  GetPage(
    name: AppRoutes.notificationSettingsScreen,
    page: () => const NotificationSettingsScreen(),
  ),
  GetPage(
    name: AppRoutes.changePasswordScreen,
    page: () => const ChangePasswordScreen(),
  ),
  GetPage(
    name: AppRoutes.aboutScreen,
    page: () => const AboutScreen(),
  ),
  GetPage(
    name: AppRoutes.helpSupportScreen,
    page: () => const HelpSupportScreen(),
  ),
  GetPage(
    name: AppRoutes.contactSupportScreen,
    page: () => const ContactSupportScreen(),
  ),
  GetPage(
    name: AppRoutes.privacyPolicyScreen,
    page: () => const PrivacyPolicyScreen(),
  ),
  GetPage(
    name: AppRoutes.termsConditionsScreen,
    page: () => const TermsConditionsScreen(),
  ),

  //===========================================



  GetPage(name: AppRoutes.signUpScreen, page: () => const SignUpScreen()),
  GetPage(
    name: AppRoutes.chatDetailScreen,
    page: () => const ChatDetailScreen(),
  ),
  GetPage(
    name: AppRoutes.notificationScreen,
    page: () => const NotificationScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => NotificationController())),
  ),
  // app_routes_file.dart — GetPage list e add koro
  GetPage(
    name: AppRoutes.announcementListScreen,
    page: () => const AnnouncementListScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => AnnouncementController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.announcementDetailScreen,
    page: () => const AnnouncementDetailScreen(),
  ),
  GetPage(
    name: AppRoutes.createAnnouncementScreen,
    page: () => const CreateAnnouncementScreen(),
  ),
  GetPage(
    name: AppRoutes.maintenanceListScreen,
    page: () => const MaintenanceListScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => MaintenanceController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.maintenanceIssueDetailScreen,
    page: () => const MaintenanceIssueDetailScreen(),
  ),
  GetPage(
    name: AppRoutes.logIssueScreen,
    page: () => const LogIssueScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => MaintenanceController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.assignContractorScreen,
    page: () => const AssignContractorScreen(),
  ),
  // app_routes_file.dart
  GetPage(
    name: AppRoutes.financeScreen,
    page: () => const FinanceScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => FinanceController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.transactionHistoryScreen,
    page: () => const TransactionHistoryScreen(),
  ),
  GetPage(
    name: AppRoutes.paymentRecordDetailScreen,
    page: () => const PaymentRecordDetailScreen(),
  ),
  GetPage(
    name: AppRoutes.rentDueDetailScreen,
    page: () => const RentDueDetailScreen(),
  ),
  GetPage(name: AppRoutes.addChargeScreen, page: () => const AddChargeScreen()),
  GetPage(
    name: AppRoutes.paymentReminderScreen,
    page: () => const PaymentReminderScreen(),
  ),
  GetPage(
    name: AppRoutes.recordPaymentSelectScreen,
    page: () => const RecordPaymentSelectScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => FinanceController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.recordPaymentDetailsScreen,
    page: () => const RecordPaymentDetailsScreen(),
  ),
  GetPage(
    name: AppRoutes.paymentSuccessScreen,
    page: () => const PaymentSuccessScreen(),
  ),
  GetPage(
    name: AppRoutes.propertyFormScreen,
    page: () => const PropertyFormScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => PropertiesController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.propertyDetailScreen,
    page: () => const PropertyDetailScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => PropertyDetailController(), fenix: true),
    ),
  ),
  GetPage(
    name: AppRoutes.tenantDetailsScreen,
    page: () => const TenantDetailsScreen(),
  ),
  // app_routes_file.dart
  GetPage(name: AppRoutes.propertyPhotosScreen, page: () => const PropertyPhotosScreen()),
  GetPage(name: AppRoutes.floorPlansScreen, page: () => const FloorPlansScreen()),
  GetPage(name: AppRoutes.servicesMetersScreen, page: () => const ServicesMetersScreen()),
  GetPage(name: AppRoutes.serviceDetailScreen, page: () => const ServiceDetailScreen()),
  GetPage(name: AppRoutes.serviceEditScreen, page: () => const ServiceEditScreen()),
  GetPage(name: AppRoutes.complianceHubScreen, page: () => const ComplianceHubScreen()),
  GetPage(name: AppRoutes.certificateListScreen, page: () => const CertificateListScreen()),
  GetPage(name: AppRoutes.gasCertificateDetailScreen, page: () => const GasCertificateDetailScreen()),
  GetPage(name: AppRoutes.otherDocumentsScreen, page: () => const OtherDocumentsScreen()),
  GetPage(name: AppRoutes.safetyAlarmsScreen, page: () => const SafetyAlarmsScreen()),
  GetPage(name: AppRoutes.appliancesScreen, page: () => const AppliancesScreen()),
  GetPage(name: AppRoutes.inspectionsScreen, page: () => const InspectionsScreen()),
  GetPage(name: AppRoutes.houseRulesScreen, page: () => const HouseRulesScreen()),
  GetPage(name: AppRoutes.binsScheduleScreen, page: () => const BinsScheduleScreen()),
  // app_routes_file.dart
  GetPage(name: AppRoutes.nidDocumentScreen, page: () => const NidDocumentScreen()),
  GetPage(name: AppRoutes.leaseAgreementScreen, page: () => const LeaseAgreementScreen()),
  GetPage(name: AppRoutes.tenantDepositScreen, page: () => const TenantDepositScreen()),
  GetPage(name: AppRoutes.tenantPaymentsHistoryScreen, page: () => const TenantPaymentsHistoryScreen()),
  GetPage(name: AppRoutes.tenantKeysScreen, page: () => const TenantKeysScreen()),
  GetPage(name: AppRoutes.tenantEditKeysScreen, page: () => const TenantEditKeysScreen()),
  GetPage(name: AppRoutes.tenantNotesScreen, page: () => const TenantNotesScreen()),
  GetPage(name: AppRoutes.tenantAddNoteScreen, page: () => const TenantAddNoteScreen()),
  GetPage(name: AppRoutes.landlordTenantDocumentsScreen, page: () => const landlord_doc.TenantDocumentsScreen()),
  GetPage(name: AppRoutes.inviteTenantStep1Screen, page: () => const InviteTenantStep1Screen()),
  GetPage(name: AppRoutes.inviteTenantStep2Screen, page: () => const InviteTenantStep2Screen()),
  GetPage(name: AppRoutes.inviteTenantStep3Screen, page: () => const InviteTenantStep3Screen()),
  // app_routes_file.dart
  GetPage(name: AppRoutes.safetyAlarmsScreen, page: () => const SafetyAlarmsScreen()),
  GetPage(name: AppRoutes.appliancesScreen, page: () => const AppliancesScreen()),
  GetPage(name: AppRoutes.inspectionsScreen, page: () => const InspectionsScreen(), binding: BindingsBuilder(() => Get.lazyPut(() => InspectionsController(), fenix: true)),),
  GetPage(name: AppRoutes.conductInspectionScreen, page: () => const ConductInspectionScreen()),
  GetPage(name: AppRoutes.inspectionReportScreen, page: () => const InspectionReportScreen()),
  GetPage(name: AppRoutes.houseRulesScreen, page: () => const HouseRulesScreen(), binding: BindingsBuilder(() => Get.lazyPut(() => HouseRulesController(), fenix: true)),),
  GetPage(name: AppRoutes.editHouseRulesScreen, page: () => const EditHouseRulesScreen()),
  GetPage(name: AppRoutes.inventoryScreen, page: () => const InventoryScreen(), binding: BindingsBuilder(() => Get.lazyPut(() => InventoryController(), fenix: true)),),
  GetPage(name: AppRoutes.roomItemsScreen, page: () => const RoomItemsScreen()),
  // app_routes_file.dar
  GetPage(name: AppRoutes.unitDetailScreen, page: () => const UnitDetailScreen()),
  GetPage(name: AppRoutes.addUnitScreen, page: () => const AddUnitScreen(), binding: BindingsBuilder(() => Get.put(UnitDetailController())),),
  // Same form in edit mode; UnitDetailController is already alive from the unit detail screen.
  GetPage(name: AppRoutes.editUnitScreen, page: () => const AddUnitScreen()),
  GetPage(name: AppRoutes.keysAccessScreen, page: () => const KeysAccessScreen()),
  GetPage(name: AppRoutes.addKeySetScreen, page: () => const KeySetFormScreen()),
  GetPage(name: AppRoutes.editKeySetScreen, page: () => const KeySetFormScreen()),
  // app_routes_file.dart
  GetPage(
    name: AppRoutes.smartRemindersScreen,
    page: () => const SmartRemindersScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SmartRemindersController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.smartRemindersViewAllScreen,
    page: () => const SmartRemindersViewAllScreen(),
  ),
  GetPage(
    name: AppRoutes.smartReminderDetailScreen,
    page: () => const SmartReminderDetailScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => SmartRemindersController(), fenix: true),
    ),
  ),
  GetPage(name: AppRoutes.addSmartReminderScreen, page: () => const AddSmartReminderScreen()),
  GetPage(
    name: AppRoutes.tenantsDirectoryScreen,
    page: () => const TenantsDirectoryScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantsDirectoryController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.contractorsScreen,
    page: () => const ContractorsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContractorsController(), fenix: true)),
  ),
  GetPage(name: AppRoutes.inviteContractorScreen, page: () => const InviteContractorScreen()),
  GetPage(
    name: AppRoutes.contractorDetailScreen,
    page: () => const ContractorDetailScreen(),
    binding: BindingsBuilder(
      () => Get.lazyPut(() => ContractorsController(), fenix: true),
    ),
  ),
  GetPage(name: AppRoutes.contractorReviewsScreen, page: () => const ContractorReviewsScreen()),


  //==============================================Tenant ================================

  GetPage(
    name: AppRoutes.tenantInventoryListScreen,
    page: () => const TenantInventoryListScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantInventoryDetailsScreen,
    page: () => const TenantInventoryDetailsScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantSafetyAndAlarmsScreen,
    page: () => const TenantSafetyAndAlarmsScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantComplianceScreen,
    page: () => const TenantComplianceScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantComplianceDetailScreen,
    page: () => const TenantComplianceDetailScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantBinsScreen,
    page: () => const TenantBinsScreen(),
  ),

  GetPage(
    name: AppRoutes.tenantMaintenanceTapScreen,
    page: () => const MaintenanceTapScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => MantenanceTapController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantMaintenanceIssueScreen,
    page: () => const MaintenanceIssueScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => MaintenanceIssueContrller(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantViewAllContractorAssignScreen,
    page: () => const ViewAllContractorAssignScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ViewAllContractorAssignController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantMainHomeScreen,
    page: () => const TenantMainHomeScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantMainHomeController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantReportIssueScreen,
    page: () => const TenantReportIssueScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantReportIssueController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantPaymentsScreen,
    page: () => const TenantPaymentsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantPaymentsController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantAnnouncementsScreen,
    page: () => const TenantAnnouncementsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantAnnouncementsController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantAnnouncementDetailsScreen,
    page: () => const TenantAnnouncementDetailsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantAnnouncementDetailsController(), fenix: true)),
  ),

  GetPage(
    name: AppRoutes.tenantActiveTenancyScreen,
    page: () => const TenantActiveTenancyScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantActiveTenancyController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantGalleryScreen,
    page: () => const TenantGalleryScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantGalleryController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantHouseRulesScreen,
    page: () => const TenantHouserRulesScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantHouserRulesController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantServicesMetersScreen,
    page: () => const TenantServicesMetersScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantServicesMetersController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantServicesMetersDetailsScreen,
    page: () => const TenantServicesMetersDetailsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantServicesMetersDetailsController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.tenantDocumentsScreen,
    page: () => const TenantDocumentScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TenantDocumentController(), fenix: true)),
  ),

  GetPage(
    name: AppRoutes.tenantContractorListScreen,
    page: () => const TenantContractorListScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantContractorDetailsScreen,
    page: () => const TenantContractorDetailsScreen(),
  ),
  GetPage(
    name: AppRoutes.tenantEmergencyContactScreen,
    page: () => const TenantEmergencyContactScreen(),
  ),

  //============================================== Contractor ================================
  GetPage(
    name: AppRoutes.contractorEmergencyContact,
    page: () => const ContractorEmergencyContact(),
  ),
  GetPage(
    name: AppRoutes.contractorTenantListScreen,
    page: () => const ContractorTenantListScreen(),
  ),
  GetPage(
    name: AppRoutes.contractorTenantDetailsScreen,
    page: () => const ContractorTenantDetailsScreen(),
  ),

  GetPage(
    name: AppRoutes.contractorHomeTapScreen,
    page: () => const ContractorHomeTapScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContractorHomeTapController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.contractorJobTapScreen,
    page: () => const ContrutorJobTapScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContrutorJobTapController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.contractorJobDetailsScreen,
    page: () => const ContrutorJobDetailsScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContrutorJobDetailsController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.contractorScheduleVisitScreen,
    page: () => const ContrutorScheduleVisitScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContrutorScheduleVisitController(), fenix: true)),
  ),
  GetPage(
    name: AppRoutes.contractorInvoiceSubmissionScreen,
    page: () => const ContrutorInvoiceSubmissionScreen(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ContrutorInvoiceSubmissionController(), fenix: true)),
  ),
];
