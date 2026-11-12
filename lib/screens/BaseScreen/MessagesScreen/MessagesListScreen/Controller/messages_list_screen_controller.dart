import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../utils/log_print.dart';
import '../../Widget/conversation_tile.dart';

class MessagesListScreenController extends GetxController {
  final searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxList<ConversationModel> allConversations = <ConversationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt unreadChatsCount = 0.obs;
  final RxInt totalUnreadMessages = 0.obs;

  bool get isContractor => selectedUserRole == AppUserType.contractor;

  List<ConversationModel> get conversations {
    final q = searchQuery.value.trim().toLowerCase();
    final list = List<ConversationModel>.from(allConversations);
    list.sort((a, b) {
      final aTime = a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    if (q.isEmpty) return list;
    return list
        .where(
          (c) =>
              c.title.toLowerCase().contains(q) ||
              c.subtitleLines.any((l) => l.toLowerCase().contains(q)),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchChats();
  }

  Future<void> fetchChats() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.chats,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<dynamic> list = const [];
        if (data is Map) {
          list = data['chats'] as List<dynamic>? ?? const [];
          unreadChatsCount.value =
              (data['unreadChatsCount'] as num?)?.toInt() ?? 0;
          totalUnreadMessages.value =
              (data['totalUnreadMessages'] as num?)?.toInt() ?? 0;
        } else if (data is List) {
          list = data;
        }

        final parsed = list
            .whereType<Map>()
            .map((e) => ConversationModel.fromJson(Map<String, dynamic>.from(e)))
            .where((c) => c.id.isNotEmpty)
            .toList();

        parsed.sort((a, b) {
          final aTime = a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });

        allConversations.assignAll(parsed);
      }
    } catch (e) {
      errorLog('fetchChats', e);
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  /// Updates preview/timestamp for a chat after a message is sent.
  void updateConversationPreview({
    required String chatId,
    required String preview,
    DateTime? sentAt,
  }) {
    final index = allConversations.indexWhere((c) => c.id == chatId);
    final now = sentAt ?? DateTime.now();

    if (index < 0) {
      // Chat missing from list — pull fresh data from API.
      fetchChats();
      return;
    }

    final current = allConversations[index];
    final updated = current.copyWith(
      subtitleLines: [preview],
      timestamp: ConversationModel.formatTimestamp(now),
      lastMessageAt: now,
    );

    // Move this chat to the top so latest message appears first.
    allConversations.removeAt(index);
    allConversations.insert(0, updated);
  }

  Future<void> onOpenConversation(ConversationModel conversation) async {
    await Get.toNamed(AppRoutes.chatDetailScreen, arguments: conversation);
    await fetchChats();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
