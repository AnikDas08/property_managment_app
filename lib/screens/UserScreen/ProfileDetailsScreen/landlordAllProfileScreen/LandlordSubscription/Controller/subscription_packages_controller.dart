import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';

class SubscriptionPackageModel {
  final String id;
  final String name;
  final String description;
  final double monthlyPrice;
  final double yearlyPrice;
  final List<String> features;
  final bool isPopular;
  final bool isCurrent;
  final bool hasTrial;
  final int trialDays;
  final int? maxProperties;
  final int? maxFlats;
  final String? stripeMonthlyPriceId;
  final String? stripeYearlyPriceId;

  const SubscriptionPackageModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.features,
    this.isPopular = false,
    this.isCurrent = false,
    this.hasTrial = false,
    this.trialDays = 0,
    this.maxProperties,
    this.maxFlats,
    this.stripeMonthlyPriceId,
    this.stripeYearlyPriceId,
  });

  String priceLabel({required bool yearly}) {
    final price = yearly ? yearlyPrice : monthlyPrice;
    final value = price % 1 == 0
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
    return '£$value';
  }

  String billingLabel({required bool yearly}) =>
      yearly ? 'per year' : 'per month';

  factory SubscriptionPackageModel.fromJson(
    Map<String, dynamic> json, {
    String? currentPackageId,
  }) {
    final features = <String>[];
    if (json['features'] is List) {
      for (final f in json['features'] as List) {
        final text = f?.toString().trim() ?? '';
        if (text.isNotEmpty) features.add(text);
      }
    }

    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';

    return SubscriptionPackageModel(
      id: id,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      monthlyPrice: (json['monthlyPrice'] as num?)?.toDouble() ?? 0,
      yearlyPrice: (json['yearlyPrice'] as num?)?.toDouble() ?? 0,
      features: features,
      isPopular: json['isPopular'] == true,
      isCurrent: json['isCurrent'] == true ||
          (currentPackageId != null &&
              currentPackageId.isNotEmpty &&
              id == currentPackageId),
      hasTrial: json['hasTrial'] == true,
      trialDays: (json['trialDays'] as num?)?.toInt() ?? 0,
      maxProperties: (json['maxProperties'] as num?)?.toInt(),
      maxFlats: (json['maxFlats'] as num?)?.toInt(),
      stripeMonthlyPriceId: json['stripeMonthlyPriceId']?.toString(),
      stripeYearlyPriceId: json['stripeYearlyPriceId']?.toString(),
    );
  }
}

class SubscriptionPackagesController extends GetxController {
  final RxList<SubscriptionPackageModel> packages =
      <SubscriptionPackageModel>[].obs;
  final RxString selectedPackageId = ''.obs;
  final RxBool isYearly = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isCheckingOut = false.obs;
  String? _currentPackageId;

  @override
  void onInit() {
    super.onInit();
    fetchPackages();
  }

  Future<void> fetchPackages() async {
    isLoading.value = true;
    try {
      await _loadCurrentPackageId();

      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.packages,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        final parsed = list
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => SubscriptionPackageModel.fromJson(
                json,
                currentPackageId: _currentPackageId,
              ),
            )
            .where((p) => p.id.isNotEmpty && p.name.isNotEmpty)
            .toList();

        packages.value = parsed;

        if (parsed.isNotEmpty) {
          final current = parsed.where((p) => p.isCurrent).toList();
          final popular = parsed.where((p) => p.isPopular).toList();
          selectedPackageId.value = current.isNotEmpty
              ? current.first.id
              : (popular.isNotEmpty ? popular.first.id : parsed.first.id);
        }
      }
    } catch (e) {
      errorLog('fetchPackages', e);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> _loadCurrentPackageId() async {
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.mySubscription,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map && data['subscription'] is Map) {
          final sub = data['subscription'] as Map;
          final package = sub['packageId'];
          if (package is Map) {
            _currentPackageId =
                package['_id']?.toString() ?? package['id']?.toString();
          } else if (package != null) {
            _currentPackageId = package.toString();
          }
          final planType = sub['planType']?.toString().toLowerCase();
          if (planType == 'yearly') isYearly.value = true;
        }
      }
    } catch (e) {
      errorLog('_loadCurrentPackageId', e);
    }
  }

  void selectPackage(String id) {
    if (id.isEmpty || selectedPackageId.value == id) return;
    selectedPackageId.value = id;
    update();
  }

  void setBillingYearly(bool yearly) {
    if (isYearly.value == yearly) return;
    isYearly.value = yearly;
    update();
  }

  Future<void> continueWithPackage() async {
    if (isCheckingOut.value) return;

    SubscriptionPackageModel? selected;
    for (final p in packages) {
      if (p.id == selectedPackageId.value) {
        selected = p;
        break;
      }
    }
    if (selected == null) {
      AppSnackBar.error('Please select a package');
      return;
    }

    isCheckingOut.value = true;
    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.subscriptionCheckout,
        body: {
          'packageId': selected.id,
          'planType': isYearly.value ? 'yearly' : 'monthly',
        },
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final url = _extractCheckoutUrl(response['data']);
        if (url == null || url.isEmpty) {
          AppSnackBar.error('Checkout URL not found');
          return;
        }

        final uri = Uri.tryParse(url);
        if (uri == null) {
          AppSnackBar.error('Invalid checkout URL');
          return;
        }

        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          AppSnackBar.error('Unable to open checkout');
        }
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to start checkout');
      }
    } catch (e) {
      errorLog('continueWithPackage', e);
      AppSnackBar.error('Failed to start checkout');
    } finally {
      isCheckingOut.value = false;
      update();
    }
  }

  String? _extractCheckoutUrl(dynamic data) {
    if (data is String && data.startsWith('http')) return data;
    if (data is Map) {
      final candidates = [
        data['url'],
        data['checkoutUrl'],
        data['sessionUrl'],
        data['paymentUrl'],
        data['stripeUrl'],
        if (data['session'] is Map) (data['session'] as Map)['url'],
      ];
      for (final c in candidates) {
        final value = c?.toString() ?? '';
        if (value.startsWith('http')) return value;
      }
    }
    return null;
  }

  void openMySubscription() {
    Get.toNamed(AppRoutes.landlordSubscriptionScreen);
  }
}
