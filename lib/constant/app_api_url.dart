import '../utils/log_print.dart';

class AppApiUrl {
  AppApiUrl._privateConstructor();

  static final AppApiUrl _instance = AppApiUrl._privateConstructor();

  static AppApiUrl get instance => _instance;

  // ==================== Domain ====================
  static final String domain = _getDomain();
  static final String socket = _getDomain();
  final String baseUrl = "$domain/api/v1";
  final String imgBaseUrl = domain;

  // ==================== Auth ====================
  final String register = "/auth/signup";
  final String registerVerifyOtp = "/auth/verify-email";
  final String singIn = "/auth/login";
  final String forgotPassword = "/auth/forget-password";
  final String forgotVerifyOtp = "/auth/verify-email";
  final String resendOtp = "/auth/resend-otp";
  final String resetPassword = "/auth/reset-password";

  // ==================== Home Screen ====================
  final String landlordDashboard = "/landlords/dashboard";

  // ==================== Announcements ====================
  final String announcements = "/announcements";
  final String tenantMyAnnouncements = "/announcements/my-announcements";

  String announcementById(String id) => "$announcements/$id";
  String tenantAnnouncementById(String id) => "/announcements/my-announcements/$id";

  // ==================== Maintenance ====================
  final String maintenance = "/maintenance";
  final String contractorJobs = "/maintenance/contractor/jobs";

  String maintenanceById(String id) => "$maintenance/$id";
  String maintenanceScheduleVisit(String id) => "$maintenance/$id/schedule-visit";
  String maintenanceStartJob(String id) => "$maintenance/$id/start-job";
  String maintenanceSubmitInvoice(String id) => "$maintenance/$id/submit-invoice";
  String maintenanceSuggestedContractors(String id) => "$maintenance/$id/suggested-contractors";
  String maintenanceCancel(String id) => "$maintenance/$id/cancel";
  String maintenanceAssignContractor(String id) =>
      "$maintenance/$id/assign-contractor";

  // ==================== Smart Reminders ====================
  final String smartReminders = "/smart-reminders";

  String smartReminderById(String id) => "$smartReminders/$id";
  final String utilsRemindersToggleByType = "/utils-reminders/toggle-by-type";
  final String utilsRemindersAll = "/utils-reminders/all";
  final String utilsMyReminders = "/utils-reminders/my-reminders";
  final String binCollections = "/bin-collections";

  // ==================== Contractors ====================
  final String contractors = "/contractors";
  final String inviteContractor = "/contractors/invite";
  final String contractorDashboard = "/contractors/dashboard";
  final String contractorMyReviews = "/reviews/contractor/my-reviews";
  final String contractorAssignedProperties = "/contractors/assigned-properties";
  final String contractorEarnings = "/contractors/earnings";
  final String contractorTenants = "/contractors/tenants";
  final String contractorEmergencyContacts = "/contractors/emergency-contacts";

  String contractorTenantById(String id) => "/contractors/tenants/$id";

  String contractorById(String id) => "$contractors/$id";

  String contractorReviews(String contractorId) =>
      "/reviews/contractor/$contractorId";

  // ==================== Properties ====================
  final String properties = "/properties";
  final String appOptions = "/app-options";
  final String flats = "/flats";
  final String inviteTenant = "/tenants/invite";
  final String tenants = "/tenants";
  final String tenantDashboard = "/tenants/dashboard";
  final String tenantMyTenancy = "/tenants/my-tenancy";

  String tenantDocuments(String tenantId) => "$tenants/$tenantId/documents";

  String tenantNotes(String tenantId) => "$tenants/$tenantId/notes";

  String tenantNote(String tenantId, String noteId) =>
      "$tenants/$tenantId/notes/$noteId";

  String propertyHouseRules(String propertyId) =>
      "$properties/$propertyId/house-rules";

  String flatSafetyAlarms(String flatId) => "$flats/$flatId/safety-alarms";

  String flatSafetyAlarm(String flatId, String alarmId) =>
      "$flats/$flatId/safety-alarms/$alarmId";

  String flatAppliances(String flatId) => "$flats/$flatId/appliances";

  String flatAppliance(String flatId, String applianceId) =>
      "$flats/$flatId/appliances/$applianceId";

  String flatUtilities(String flatId) => "$flats/$flatId/utilities";

  String propertyCouncilAndParking(String propertyId) =>
      "$properties/$propertyId/council-and-parking";

  String flatById(String flatId) => "$flats/$flatId";

  String flatPhotos(String flatId) => "$flats/$flatId/photos";

  String flatRooms(String flatId) => "$flats/$flatId/rooms";

  String flatKeys(String flatId) => "$flats/$flatId/keys";

  String flatKey(String flatId, String keyId) => "$flats/$flatId/keys/$keyId";

  // ==================== Inspections ====================
  final String inspections = "/inspections";

  String inspectionById(String id) => "$inspections/$id";

  /// Room checklist pre-filled from the flat's Inventory rooms.
  String inspectionTemplate(String flatId) => "$inspections/template/flat/$flatId";

  // ==================== Inventory ====================
  final String inventoryRooms = "/inventory/rooms";
  final String inventoryItems = "/inventory/items";

  String inventoryRoom(String roomId) => "$inventoryRooms/$roomId";

  String inventoryRoomItems(String roomId) => "$inventoryRooms/$roomId/items";

  String inventoryItem(String itemId) => "$inventoryItems/$itemId";






  // ==================== Notifications ====================
  final String notifications = "/notifications";
  final String notificationPreferences = "/notification-preferences";

  String notificationRead(String id) => "$notifications/$id/read";

  // ==================== Chat / Messages ====================
  final String chats = "/chats";
  final String createChat = "/chats/create-chat";
  final String messages = "/messages";

  String chatById(String chatId) => "$chats/$chatId";

  String messagesByChatId(String chatId) => "$messages/$chatId";

  String sendMessage(String chatId) => "$messages/send-message/$chatId";

  // ==================== Finance ====================
  final String financeOverview = "/finance/overview";
  /// Transaction history (Outstanding / Paid)
  final String financeTransactions = "/finance/transactions";
  final String financeRecordPayment = "/finance/record-payment";
  final String financeCharges = "/finance/charges";
  final String financeRemindersSend = "/finance/reminders/send";
  String financeBillCancel(String id) => "/finance/bills/$id/cancel";
  String financeBillUndoPayment(String id) => "/finance/bills/$id/undo-payment";

  // ==================== Subscription ====================
  final String packages = "/packages";
  final String mySubscription = "/subscriptions/my-subscription";
  final String subscriptionCheckout = "/subscriptions/checkout-session";
  final String tenantTransactions = "/finance/tenant/transactions";
  String tenantPayStripe(String id) => "/finance/bills/$id/pay-stripe";

  // ==================== Profile ====================
  final String userProfile = "/users";
  final String userProfileInfo = "/users/profile";
  final String userDeleteProfile = "/users/profile";
  final String changePassword = "/auth/change-password";
  /// GET /rules/about?type=about|privacy|terms|guidelines
  final String rulesAbout = "/rules/about";
  final String about = "/rules/about";
  final String privacy = "/rules/privacy";
  final String terms = "/rules/terms";
  final String faqs = "/faqs";
  final String supports = "/supports";
  final String refreshToken = "/refreshToken";

  // ==================== Banner ====================
  final String banner = "/banners";

  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty || path.toLowerCase().contains("null")) {
      return "";
    }

    String cleanPath = path.replaceAll('\r', '').replaceAll('\n', '').trim();
    if (cleanPath.isEmpty || cleanPath.toLowerCase().contains("null")) {
      return "";
    }

    // Backend database stores "/uploads/certificateUrl/..." but static folder is "/uploads/certificate/..."
    if (cleanPath.contains('/uploads/certificateUrl/')) {
      cleanPath = cleanPath.replaceAll('/uploads/certificateUrl/', '/uploads/certificate/');
    }

    if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
      return cleanPath.replaceAll(' ', '%20');
    }

    final String base = instance.imgBaseUrl.endsWith('/')
        ? instance.imgBaseUrl.substring(0, instance.imgBaseUrl.length - 1)
        : instance.imgBaseUrl;

    if (!cleanPath.startsWith('/')) {
      cleanPath = '/$cleanPath';
    }

    return "$base$cleanPath".replaceAll(' ', '%20');
  }
}

String _getDomain() {
  const String liveServer = "http://2.25.113.130:8000"; // 🔴live URL
  const String localServer = "http://10.10.13.21:5000"; // 🟡 local Server

  try {
    return liveServer; // switch to localServer for local testing
  } catch (e) {
    errorLog("_getDomain", e);
    return liveServer;
  }
}


