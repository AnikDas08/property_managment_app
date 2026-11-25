import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';

class MySubscriptionModel {
  final bool hasActiveSubscription;
  final String planName;
  final String planType;
  final String status;
  final double monthlyPrice;
  final double yearlyPrice;
  final DateTime? currentPeriodEnd;
  final DateTime? currentPeriodStart;
  final bool isTrial;
  final bool cancelAtPeriodEnd;
  final List<String> features;
  final int maxProperties;
  final int maxFlats;
  final int propertiesCount;
  final int flatsCount;
  final int propertiesRemaining;
  final int flatsRemaining;
  final bool isPropertiesUnlimited;
  final bool isFlatsUnlimited;
  final String description;

  const MySubscriptionModel({
    required this.hasActiveSubscription,
    required this.planName,
    required this.planType,
    required this.status,
    required this.monthlyPrice,
    required this.yearlyPrice,
    this.currentPeriodEnd,
    this.currentPeriodStart,
    this.isTrial = false,
    this.cancelAtPeriodEnd = false,
    this.features = const [],
    this.maxProperties = 0,
    this.maxFlats = 0,
    this.propertiesCount = 0,
    this.flatsCount = 0,
    this.propertiesRemaining = 0,
    this.flatsRemaining = 0,
    this.isPropertiesUnlimited = false,
    this.isFlatsUnlimited = false,
    this.description = '',
  });

  bool get isYearly => planType.toLowerCase() == 'yearly';

  String get priceLabel {
    final price = isYearly ? yearlyPrice : monthlyPrice;
    final value =
        price % 1 == 0 ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
    final period = isYearly ? 'year' : 'month';
    return '£$value/$period';
  }

  String get renewsLabel {
    if (currentPeriodEnd == null) return '';
    final d = currentPeriodEnd!;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final prefix = cancelAtPeriodEnd ? 'Ends' : 'Renews';
    return '$prefix ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  String get subtitle {
    final parts = <String>[priceLabel];
    if (renewsLabel.isNotEmpty) parts.add(renewsLabel);
    return parts.join(' · ');
  }

  factory MySubscriptionModel.fromJson(Map<String, dynamic> json) {
    final hasActive = json['hasActiveSubscription'] == true;
    final sub = json['subscription'] is Map
        ? Map<String, dynamic>.from(json['subscription'] as Map)
        : <String, dynamic>{};
    final package = sub['packageId'] is Map
        ? Map<String, dynamic>.from(sub['packageId'] as Map)
        : <String, dynamic>{};
    final limits = json['limits'] is Map
        ? Map<String, dynamic>.from(json['limits'] as Map)
        : <String, dynamic>{};
    final usage = json['usage'] is Map
        ? Map<String, dynamic>.from(json['usage'] as Map)
        : <String, dynamic>{};

    final features = <String>[];
    if (package['features'] is List) {
      for (final f in package['features'] as List) {
        final text = f?.toString().trim() ?? '';
        if (text.isNotEmpty) features.add(text);
      }
    }

    final maxProps = (limits['maxProperties'] as num?)?.toInt() ??
        (package['maxProperties'] as num?)?.toInt() ??
        0;
    final maxFlatsVal = (limits['maxFlats'] as num?)?.toInt() ??
        (package['maxFlats'] as num?)?.toInt() ??
        0;

    final propsRemRaw = usage['propertiesRemaining'];
    final flatsRemRaw = usage['flatsRemaining'];
    final propsUnlimited = maxProps < 0 ||
        propsRemRaw?.toString().trim().toLowerCase() == 'unlimited';
    final flatsUnlimited = maxFlatsVal < 0 ||
        flatsRemRaw?.toString().trim().toLowerCase() == 'unlimited';

    return MySubscriptionModel(
      hasActiveSubscription: hasActive,
      planName: package['name']?.toString() ?? 'No plan',
      planType: sub['planType']?.toString() ?? 'monthly',
      status: sub['status']?.toString() ?? '',
      monthlyPrice: (package['monthlyPrice'] as num?)?.toDouble() ?? 0,
      yearlyPrice: (package['yearlyPrice'] as num?)?.toDouble() ?? 0,
      currentPeriodEnd:
          DateTime.tryParse(sub['currentPeriodEnd']?.toString() ?? '')
              ?.toLocal(),
      currentPeriodStart:
          DateTime.tryParse(sub['currentPeriodStart']?.toString() ?? '')
              ?.toLocal(),
      isTrial: sub['isTrial'] == true,
      cancelAtPeriodEnd: sub['cancelAtPeriodEnd'] == true,
      features: features,
      maxProperties: maxProps,
      maxFlats: maxFlatsVal,
      propertiesCount: (usage['propertiesCount'] as num?)?.toInt() ?? 0,
      flatsCount: (usage['flatsCount'] as num?)?.toInt() ?? 0,
      propertiesRemaining: _parseIntOrZero(propsRemRaw),
      flatsRemaining: _parseIntOrZero(flatsRemRaw),
      isPropertiesUnlimited: propsUnlimited,
      isFlatsUnlimited: flatsUnlimited,
      description: package['description']?.toString() ?? '',
    );
  }

  static int _parseIntOrZero(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }
}

class LandlordSubscriptionController extends GetxController {
  final Rxn<MySubscriptionModel> subscription = Rxn<MySubscriptionModel>();
  final RxBool isLoading = false.obs;

  List<String> get features => subscription.value?.features ?? const [];

  @override
  void onInit() {
    super.onInit();
    fetchMySubscription();
  }

  Future<void> fetchMySubscription() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.mySubscription,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          subscription.value = MySubscriptionModel.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('fetchMySubscription', e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void managePlan() {
    Get.toNamed(AppRoutes.subscriptionPackagesScreen);
  }
}
