import 'package:flutter/foundation.dart';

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
  final String resetPassword = "/auth/reset-password";

  // ==================== Home Screen ====================
  final String landlordDashboard = "/landlords/dashboard";

  // ==================== Properties ====================
  final String properties = "/properties";
  final String appOptions = "/app-options";
  final String flats = "/flats";
  final String inviteTenant = "/tenants/invite";

  String propertyHouseRules(String propertyId) =>
      "$properties/$propertyId/house-rules";

  String flatSafetyAlarms(String flatId) => "$flats/$flatId/safety-alarms";

  String flatSafetyAlarm(String flatId, String alarmId) =>
      "$flats/$flatId/safety-alarms/$alarmId";

  String flatAppliances(String flatId) => "$flats/$flatId/appliances";

  String flatAppliance(String flatId, String applianceId) =>
      "$flats/$flatId/appliances/$applianceId";

  String flatRooms(String flatId) => "$flats/$flatId/rooms";

  // ==================== Inventory ====================
  final String inventoryRooms = "/inventory/rooms";
  final String inventoryItems = "/inventory/items";

  String inventoryRoom(String roomId) => "$inventoryRooms/$roomId";

  String inventoryRoomItems(String roomId) => "$inventoryRooms/$roomId/items";

  String inventoryItem(String itemId) => "$inventoryItems/$itemId";






  // ==================== Profile ====================
  final String userProfile = "/users";
  final String userProfileInfo = "/users/profile";
  final String userDeleteProfile = "/users/profile";
  final String changePassword = "/auth/change-password";
  final String about = "/rules/about";
  final String privacy = "/rules/privacy";
  final String terms = "/rules/terms";
  final String faqs = "/faqs";
  final String refreshToken = "/refreshToken";

  // ==================== Banner ====================
  final String banner = "/banners";

  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty || path.toLowerCase().contains("null")) {
      return "";
    }

    String cleanPath = path;

    // Backend database stores "/uploads/certificateUrl/..." but static folder is "/uploads/certificate/..."
    if (cleanPath.contains('/uploads/certificateUrl/')) {
      cleanPath = cleanPath.replaceAll('/uploads/certificateUrl/', '/uploads/certificate/');
    }

    if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
      return cleanPath;
    }

    final String base = instance.imgBaseUrl.endsWith('/')
        ? instance.imgBaseUrl.substring(0, instance.imgBaseUrl.length - 1)
        : instance.imgBaseUrl;

    if (!cleanPath.startsWith('/')) {
      cleanPath = '/$cleanPath';
    }

    return "$base$cleanPath";
  }
}

String _getDomain() {
  const String liveServer = "http://10.10.7.10:8000"; // 🔴live URL
  // const String localServer = "http://10.10.7.93:5001"; // 🟡 local Server

  try {
    if (kDebugMode) return liveServer;
    return liveServer;
  } catch (e) {
    errorLog("_getDomain", e);
    return liveServer;
  }
}


