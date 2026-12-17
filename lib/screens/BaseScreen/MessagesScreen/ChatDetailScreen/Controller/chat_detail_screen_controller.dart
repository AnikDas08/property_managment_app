import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/SocketService/socket_service.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../service/storage/storage_services.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../Widget/chat_bubble.dart';
import '../../Widget/conversation_tile.dart';
import '../../MessagesListScreen/Controller/messages_list_screen_controller.dart';

class ChatDetailScreenController extends GetxController {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxString currentUserId = ''.obs;
  final RxnString pendingImagePath = RxnString();

  late final ConversationModel conversation;

  @override
  void onInit() {
    super.onInit();
    conversation = Get.arguments is ConversationModel
        ? Get.arguments as ConversationModel
        : const ConversationModel(id: '', title: 'Chat', subtitleLines: []);
    _loadCurrentUserId().then((_) => fetchMessages());
    SocketService.onUserEvent(SocketEvents.newMessage, _onSocketMessage);
  }

  /// `newMessage::<userId>` — the event is per user, not per chat, so keep
  /// only messages for this conversation.
  void _onSocketMessage(dynamic data) {
    debugPrint('💬 Socket newMessage: $data');
    final json = socketMap(data, const ['message', 'data']);
    if (json == null) return;

    final chatId = _chatIdOf(json);
    if (chatId.isNotEmpty && chatId != conversation.id) return;
    if (chatId.isEmpty) {
      // Unknown shape: just reload this chat.
      fetchMessages();
      return;
    }

    final msg = ChatMessageModel.fromJson(
      json,
      currentUserId: currentUserId.value,
      peerId: conversation.peerId,
    );
    if (msg.id.isNotEmpty && messages.any((m) => m.id == msg.id)) return;
    if (msg.isMe) {
      // Our own send: replace the local fallback bubble if there is one.
      final i = messages.indexWhere(
        (m) => m.id.isEmpty && m.isMe && m.text == msg.text,
      );
      if (i >= 0) {
        messages[i] = msg;
        return;
      }
    }

    messages.insert(0, msg);
    _stickToBottom();
    if (!msg.isMe) _markReadOnServer();
  }

  /// A message that arrives over the socket is still unread on the server.
  /// Opening a chat (GET /messages/:chatId) marks it read, so call it again
  /// quietly. Kept in [pendingMarkRead] so the list waits for it on back.
  static Future<void>? pendingMarkRead;

  void _markReadOnServer() {
    final chatId = conversation.id;
    if (chatId.isEmpty) return;
    final previous = pendingMarkRead ?? Future<void>.value();
    pendingMarkRead = previous.then((_) async {
      try {
        await ApiServices.instance.getServices(
          AppApiUrl.instance.messagesByChatId(chatId),
        );
      } catch (e) {
        errorLog('_markReadOnServer', e);
      }
    });
  }

  static String _chatIdOf(Map<String, dynamic> json) {
    final chat = json['chatId'] ?? json['chat'];
    if (chat is Map) return (chat['_id'] ?? chat['id'] ?? '').toString();
    return chat?.toString() ?? '';
  }

  Future<void> _loadCurrentUserId() async {
    try {
      final data = await StorageServices.instance.getLogDedData();
      final nested = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data['data'] is Map
              ? Map<String, dynamic>.from(data['data'] as Map)
              : null;
      currentUserId.value = data['_id']?.toString() ??
          data['id']?.toString() ??
          data['userId']?.toString() ??
          nested?['_id']?.toString() ??
          nested?['id']?.toString() ??
          '';
      debugPrint('>>> chat currentUserId=${currentUserId.value}');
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
            .whereType<Map>()
            .map(
              (json) => ChatMessageModel.fromJson(
                Map<String, dynamic>.from(json),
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

  Future<void> pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file == null) return;
      pendingImagePath.value = file.path;
    } catch (e) {
      errorLog('pickImage', e);
      AppSnackBar.error('Failed to pick image');
    }
  }

  void clearPendingImage() {
    pendingImagePath.value = null;
  }

  void _syncChatListPreview({required String preview, DateTime? sentAt}) {
    if (!Get.isRegistered<MessagesListScreenController>()) return;
    Get.find<MessagesListScreenController>().updateConversationPreview(
      chatId: conversation.id,
      preview: preview,
      sentAt: sentAt ?? DateTime.now(),
    );
  }

  Future<void> onSend() async {
    final text = messageController.text.trim();
    final imagePath = pendingImagePath.value;
    final chatId = conversation.id;

    if (chatId.isEmpty) return;
    if (text.isEmpty && (imagePath == null || imagePath.isEmpty)) return;
    if (isSending.value) return;

    isSending.value = true;
    try {
      final bodyData = <String, dynamic>{
        'text': text,
      };

      final files = <Map<String, String>>[];
      if (imagePath != null && imagePath.isNotEmpty) {
        files.add({'name': 'image', 'image': imagePath});
      }

      final url = AppApiUrl.instance.sendMessage(chatId);
      debugPrint('>>> POST $url data=${jsonEncode(bodyData)} image=$imagePath');

      // form-data: data (JSON text) + optional image (file)
      final response = await ApiServices.instance.multipartImage(
        url,
        method: 'POST',
        body: {'data': jsonEncode(bodyData)},
        files: files,
      );

      debugPrint('>>> send-message response=$response');

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        messageController.clear();
        pendingImagePath.value = null;

        final data = response['data'];
        Map<String, dynamic>? messageJson;
        if (data is Map) {
          if (data['message'] is Map) {
            messageJson = Map<String, dynamic>.from(data['message'] as Map);
          } else if (data['_id'] != null || data['text'] != null) {
            messageJson = Map<String, dynamic>.from(data);
          }
        }

        final preview = text.isNotEmpty
            ? text
            : (imagePath != null && imagePath.isNotEmpty ? 'Photo' : 'Message');

        if (messageJson != null) {
          final sent = ChatMessageModel.fromJson(
            messageJson,
            currentUserId: currentUserId.value,
            peerId: conversation.peerId,
            forceIsMe: true,
          );
          // The socket echo may have added it already.
          if (sent.id.isEmpty || !messages.any((m) => m.id == sent.id)) {
            messages.insert(0, sent);
          }
          _stickToBottom();
          _syncChatListPreview(
            preview: sent.text.trim().isNotEmpty ? sent.text : preview,
            sentAt: sent.createdAt,
          );
        } else {
          // Fallback local bubble on the right, then refresh from API.
          messages.insert(
            0,
            ChatMessageModel(
              text: text,
              imageUrl: null,
              time: 'Now',
              isMe: true,
              status: 'Sent',
              createdAt: DateTime.now(),
              senderId: currentUserId.value,
            ),
          );
          _stickToBottom();
          _syncChatListPreview(preview: preview);
          await fetchMessages();
        }
      } else {
        AppSnackBar.error(
          response?['message']?.toString() ?? 'Failed to send message',
        );
      }
    } catch (e) {
      errorLog('onSend', e);
      AppSnackBar.error('Failed to send message');
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    SocketService.offUserEvent(SocketEvents.newMessage, _onSocketMessage);
    if (Get.isRegistered<MessagesListScreenController>()) {
      Get.find<MessagesListScreenController>().refreshAfterChat(conversation.id);
    }
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
