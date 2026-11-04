import 'package:get/get.dart';

import '../../constant/app_api_url.dart';
import '../../routes/app_routes/app_routes.dart';
import '../../screens/BaseScreen/MessagesScreen/Widget/conversation_tile.dart';
import '../../utils/log_print.dart';
import '../../widget/app_snack_bar/app_snack_bar.dart';
import '../api/api_service.dart';

class ChatNavigator {
  ChatNavigator._();

  static bool _isOpening = false;

  /// Creates (or reuses) a chat with [participantId], then opens chat detail.
  static Future<void> openChatWithParticipant({
    required String participantId,
    String? participantName,
    String? avatarUrl,
  }) async {
    final id = participantId.trim();
    if (id.isEmpty) {
      AppSnackBar.error('User not available for messaging');
      return;
    }
    if (_isOpening) return;
    _isOpening = true;

    try {
      final response = await ApiServices.instance.postServices(
        url: AppApiUrl.instance.createChat,
        body: {'participant': id},
      );

      if (response == null) {
        AppSnackBar.error('Failed to start chat');
        return;
      }

      if (response['success'] != true &&
          response['statusCode'] != 200 &&
          response['statusCode'] != 201) {
        AppSnackBar.error(
          response['message']?.toString() ?? 'Failed to start chat',
        );
        return;
      }

      final conversation = _parseConversation(
        response['data'],
        fallbackParticipantId: id,
        fallbackName: participantName,
        fallbackAvatar: avatarUrl,
      );

      if (conversation == null || conversation.id.isEmpty) {
        AppSnackBar.error('Failed to open chat');
        return;
      }

      await Get.toNamed(
        AppRoutes.chatDetailScreen,
        arguments: conversation,
      );
    } catch (e) {
      errorLog('openChatWithParticipant', e);
      AppSnackBar.error('Failed to start chat');
    } finally {
      _isOpening = false;
    }
  }

  static ConversationModel? _parseConversation(
    dynamic data, {
    required String fallbackParticipantId,
    String? fallbackName,
    String? fallbackAvatar,
  }) {
    Map<String, dynamic>? chatJson;
    if (data is Map<String, dynamic>) {
      if (data['chat'] is Map) {
        chatJson = Map<String, dynamic>.from(data['chat'] as Map);
      } else if (data['_id'] != null || data['id'] != null) {
        chatJson = data;
      } else if (data['data'] is Map) {
        chatJson = Map<String, dynamic>.from(data['data'] as Map);
      }
    }

    if (chatJson != null) {
      final conversation = ConversationModel.fromJson(chatJson);
      if (conversation.id.isNotEmpty) {
        // Prefer API title/avatar; fill gaps from caller context.
        if ((conversation.title.isEmpty || conversation.title == 'Chat') &&
            fallbackName != null &&
            fallbackName.isNotEmpty) {
          return ConversationModel(
            id: conversation.id,
            avatarUrl: conversation.avatarUrl ?? fallbackAvatar,
            isOnline: conversation.isOnline,
            isGroup: conversation.isGroup,
            title: fallbackName,
            tag: conversation.tag,
            subtitleLines: conversation.subtitleLines,
            timestamp: conversation.timestamp,
            unreadCount: conversation.unreadCount,
            communicationType: conversation.communicationType,
            referenceId: conversation.referenceId,
            peerId: conversation.peerId ?? fallbackParticipantId,
            peerRole: conversation.peerRole,
            lastMessageAt: conversation.lastMessageAt,
            rawData: conversation.rawData,
          );
        }
        return conversation;
      }
    }

    // Fallback: open detail with known peer even if payload shape differs.
    return ConversationModel(
      id: chatJson?['_id']?.toString() ??
          chatJson?['id']?.toString() ??
          '',
      title: fallbackName?.trim().isNotEmpty == true
          ? fallbackName!.trim()
          : 'Chat',
      avatarUrl: fallbackAvatar,
      peerId: fallbackParticipantId,
      subtitleLines: const ['No messages yet'],
    );
  }
}
