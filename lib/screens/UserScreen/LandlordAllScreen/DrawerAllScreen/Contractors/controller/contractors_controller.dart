// lib/screens/UserScreen/LandlordAllScreen/Contractors/controller/contractors_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../constant/app_api_url.dart';
import '../../../../../../routes/app_routes/app_routes.dart';
import '../../../../../../service/api/api_service.dart';
import '../../../../../../service/chat/chat_navigator.dart';
import '../../../../../../utils/log_print.dart';
import '../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../HomeTabAllScreen/Maintenance/model/contractor_model.dart';

class TradeOptionModel {
  final String id;
  final String name;
  const TradeOptionModel({required this.id, required this.name});

  factory TradeOptionModel.fromJson(Map<String, dynamic> json) {
    return TradeOptionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TradeOptionModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class ContractorsController extends GetxController {
  final RxList<ContractorModel> contractors = <ContractorModel>[].obs;
  final RxString searchQuery = ''.obs;
  final Rx<ContractorModel?> selectedContractor = Rx<ContractorModel?>(null);
  final RxBool isLoadingList = false.obs;
  final RxBool isLoadingDetail = false.obs;
  final RxBool isLoadingReviews = false.obs;
  final RxList<ReviewModel> contractorReviews = <ReviewModel>[].obs;
  final RxDouble reviewAverage = 0.0.obs;
  final RxInt reviewTotal = 0.obs;
  final RxMap<String, int> ratingDistribution = <String, int>{}.obs;

  // Invite form
  final nameController = TextEditingController();
  final companyNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final invitePasswordController = TextEditingController();
  final RxBool isCustomPassword = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxList<TradeOptionModel> tradeOptions = <TradeOptionModel>[].obs;
  final RxSet<String> selectedTradeIds = <String>{}.obs;
  final RxBool isLoadingTrades = false.obs;
  final isSendingInvite = false.obs;

  List<ContractorModel> get filteredContractors {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return contractors;
    return contractors
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.roleLabel.toLowerCase().contains(q) ||
              (c.companyName?.toLowerCase().contains(q) ?? false) ||
              (c.email?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchContractors();
  }

  Future<void> fetchContractors() async {
    isLoadingList.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractors,
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        contractors.value = list
            .whereType<Map<String, dynamic>>()
            .map(ContractorModel.fromJson)
            .toList();
      }
    } catch (e) {
      errorLog('fetchContractors', e);
    } finally {
      isLoadingList.value = false;
    }
  }

  Future<void> fetchTradeOptions() async {
    isLoadingTrades.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.appOptions,
        queryParameters: {'type': 'trade'},
      );
      if (response != null && response['success'] == true) {
        final list = response['data'] as List<dynamic>? ?? [];
        tradeOptions.value = list
            .whereType<Map<String, dynamic>>()
            .where((e) => e['isActive'] != false)
            .map(TradeOptionModel.fromJson)
            .where((t) => t.id.isNotEmpty && t.name.isNotEmpty)
            .toList();
      }
    } catch (e) {
      errorLog('fetchTradeOptions', e);
    } finally {
      isLoadingTrades.value = false;
    }
  }

  void applySearch(String v) => searchQuery.value = v;

  void openInvite() {
    nameController.clear();
    companyNameController.clear();
    emailController.clear();
    phoneController.clear();
    invitePasswordController.clear();
    isCustomPassword.value = false;
    isPasswordVisible.value = false;
    selectedTradeIds.clear();
    Get.toNamed(AppRoutes.inviteContractorScreen);
    fetchTradeOptions();
  }

  void toggleTrade(String tradeId) {
    if (selectedTradeIds.contains(tradeId)) {
      selectedTradeIds.remove(tradeId);
    } else {
      selectedTradeIds.add(tradeId);
    }
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  Future<void> sendInvite() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final companyName = companyNameController.text.trim();

    if (name.isEmpty) {
      AppSnackBar.error('Please enter contractor name');
      return;
    }
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      AppSnackBar.error('Please enter a valid email');
      return;
    }
    if (phone.isEmpty) {
      AppSnackBar.error('Please enter phone number');
      return;
    }
    if (selectedTradeIds.isEmpty) {
      AppSnackBar.error('Please select at least one trade');
      return;
    }
    if (isCustomPassword.value) {
      final pwd = invitePasswordController.text.trim();
      if (pwd.length < 8) {
        AppSnackBar.error('Password must be at least 8 characters');
        return;
      }
    }
    if (isSendingInvite.value) return;
    isSendingInvite.value = true;

    try {
      final body = <String, dynamic>{
        'name': name,
        'email': email,
        'phone': phone,
        'trades': selectedTradeIds.toList(),
      };
      if (companyName.isNotEmpty) {
        body['companyName'] = companyName;
      }
      if (isCustomPassword.value) {
        body['password'] = invitePasswordController.text.trim();
      }

      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.inviteContractor,
        body: body,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'Invite sent successfully';
        await fetchContractors();
        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to send invite');
      }
    } catch (e) {
      errorLog('sendInvite', e);
      AppSnackBar.error('Failed to send invite');
    } finally {
      isSendingInvite.value = false;
    }
  }

  Future<void> openDetail(ContractorModel c) async {
    selectedContractor.value = c;
    contractorReviews.clear();
    reviewAverage.value = c.rating ?? 0;
    reviewTotal.value = c.totalReviews;
    ratingDistribution.clear();
    Get.toNamed(AppRoutes.contractorDetailScreen);
    await fetchContractorDetail(c.id);
  }

  Future<void> fetchContractorDetail(String id) async {
    if (id.isEmpty) return;
    isLoadingDetail.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorById(id),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          selectedContractor.value = ContractorModel.fromJson(data);
        }
      }
    } catch (e) {
      errorLog('fetchContractorDetail', e);
    } finally {
      isLoadingDetail.value = false;
    }
  }

  void openReviews() {
    final id = selectedContractor.value?.id ?? '';
    Get.toNamed(AppRoutes.contractorReviewsScreen);
    if (id.isNotEmpty) fetchContractorReviews(id);
  }

  Future<void> openMessage(ContractorModel? contractor) async {
    final c = contractor ?? selectedContractor.value;
    if (c == null) return;
    await ChatNavigator.openChatWithParticipant(
      participantId: c.chatParticipantId,
      participantName: c.name,
      avatarUrl: c.avatarUrl,
    );
  }

  Future<void> fetchContractorReviews(String contractorId) async {
    if (contractorId.isEmpty) return;
    isLoadingReviews.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorReviews(contractorId),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          final summary = data['summary'];
          if (summary is Map) {
            reviewAverage.value =
                (summary['averageRating'] as num?)?.toDouble() ?? 0;
            reviewTotal.value =
                (summary['totalReviews'] as num?)?.toInt() ?? 0;
            final dist = summary['ratingDistribution'];
            if (dist is Map) {
              ratingDistribution.value = dist.map(
                (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
              );
            }
          }

          final list = data['reviews'] as List<dynamic>? ?? [];
          contractorReviews.value = list
              .whereType<Map<String, dynamic>>()
              .map(ReviewModel.fromJson)
              .toList();

          final current = selectedContractor.value;
          if (current != null && current.id == contractorId) {
            selectedContractor.value = current.copyWith(
              rating: reviewAverage.value > 0 ? reviewAverage.value : current.rating,
              totalReviews: reviewTotal.value,
              reviews: contractorReviews.toList(),
            );
          }
        }
      }
    } catch (e) {
      errorLog('fetchContractorReviews', e);
    } finally {
      isLoadingReviews.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    companyNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    invitePasswordController.dispose();
    super.onClose();
  }
}
