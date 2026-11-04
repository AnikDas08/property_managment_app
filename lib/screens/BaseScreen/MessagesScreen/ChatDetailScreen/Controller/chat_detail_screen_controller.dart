import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../Widget/chat_bubble.dart';
import '../../Widget/conversation_tile.dart';

class ChatDetailScreenController extends GetxController {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString currentUserId = ''.obs;

  late final ConversationModel conversation;

  @override
  void onInit() {
    super.onInit();
    conversation = Get.arguments is ConversationModel
        ? Get.arguments as ConversationModel
        : const ConversationModel(id: '', title: 'Chat', subtitleLines: []);
    _loadCurrentUserId().then((_) => fetchMessages());
  }

  Future<void> _loadCurrentUserId() async {
    try {
      final data = await StorageServices.instance.getLogDedData();
      currentUserId.value = data['_id']?.toString() ??
          data['id']?.toString() ??
          data['userId']?.toString() ??
          '';
    } catch (e) {
      errorLog('_loadCurrentUserId', e);
    }
  }

  Future<void> fetchMessages() async {
    final chatId = conversation.id;
    if (chatId.isEmpty) return;

    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.messagesByChatId(chatId),
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<dynamic> list = const [];
        if (data is Map) {
          list = data['messages'] as List<dynamic>? ?? const [];
        } else if (data is List) {
          list = data;
        }

        final parsed = list
            .whereType<Map<String, dynamic>>()
            .map(
              (json) => ChatMessageModel.fromJson(
                json,
                currentUserId: currentUserId.value,
                peerId: conversation.peerId,
              ),
            )
            .where((m) => m.id.isNotEmpty || m.text.isNotEmpty || m.imageUrl != null)
            .toList();

        // Newest first — ListView(reverse: true) pins them to the bottom.
        parsed.sort((a, b) {
          final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });

        messages.value = parsed;
        _stickToBottom();
      }
    } catch (e) {
      errorLog('fetchMessages', e);
    } finally {
      isLoading.value = false;
    }
  }

  void _stickToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      // reverse: true → offset 0 is the bottom (latest message).
      scrollController.jumpTo(0);
    });
  }

  void onMuteNotifications() {
    AppSnackBar.message('Notifications muted');
  }

  void onClearMessages() {
    messages.clear();
  }

  void onDeleteChat() {
    Get.back();
  }

  void onSend() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    messages.insert(
      0,
      ChatMessageModel(
        text: text,
        time: 'Now',
        isMe: true,
        status: 'Sent',
        createdAt: DateTime.now(),
      ),
    );
    messageController.clear();
    _stickToBottom();
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
