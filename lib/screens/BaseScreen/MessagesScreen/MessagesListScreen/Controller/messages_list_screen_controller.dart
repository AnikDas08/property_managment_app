import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../routes/app_routes/app_routes.dart';
import '../../../../../service/SocketService/socket_service.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../utils/log_print.dart';
import '../../ChatDetailScreen/Controller/chat_detail_screen_controller.dart';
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
    SocketService.onUserEvent(SocketEvents.chatListUpdate, _onChatListUpdate);
  }

  /// `chatListUpdate::<userId>` — a whole list, `{chats: [...]}`, or one
  /// updated chat. A single chat is moved to the top; anything else that
  /// cannot be read triggers a silent reload.
  void _onChatListUpdate(dynamic data) {
    debugPrint('📋 Socket chatListUpdate: $data');
    final payload = data is Map && data['data'] != null ? data['data'] : data;

    if (payload is List) {
      _replaceAll(payload);
      return;
    }
    if (payload is Map) {
      final map = Map<String, dynamic>.from(payload);
      if (map['chats'] is List) {
        _readCounts(map);
        _replaceAll(map['chats'] as List);
        return;
      }
      final chatJson = map['chat'] is Map
          ? Map<String, dynamic>.from(map['chat'] as Map)
          : map;
      if (chatJson['participants'] is List) {
        _upsertChat(chatJson, map['lastMessage']);
        return;
      }
    }
    fetchChats(silent: true);
  }

  /// `{chatId, action: moveToTop, lastMessage, chat}`. The socket's chat
  /// lists both participants and has no unreadCount, unlike GET /chats.
  void _upsertChat(Map<String, dynamic> chatJson, dynamic lastMessage) {
    final me = SocketService.userId;
    final json = Map<String, dynamic>.from(chatJson);
    json['participants'] = (json['participants'] as List)
        .whereType<Map>()
        .where((p) => (p['_id'] ?? p['id'])?.toString() != me)
        .toList();
    if (lastMessage is Map) json['lastMessage'] = lastMessage;

    final id = (json['_id'] ?? json['id'] ?? '').toString();
    if (id.isEmpty) return;
    final i = allConversations.indexWhere((c) => c.id == id);
    final previousUnread = i >= 0 ? allConversations[i].unreadCount : 0;

    final last = json['lastMessage'];
    final sender = last is Map ? last['sender'] : null;
    final senderId =
        (sender is Map ? sender['_id'] : sender)?.toString() ?? '';
    final fromMe = senderId.isNotEmpty && senderId == me;

    final sentAt = last is Map
        ? DateTime.tryParse(last['createdAt']?.toString() ?? '')
        : null;
    final seenUntil = _seenUntil[id];
    final alreadySeen =
        seenUntil != null && sentAt != null && !sentAt.isAfter(seenUntil);

    if (_isChatOpen(id) || alreadySeen) {
      json['unreadCount'] = 0;
    } else if (fromMe) {
      json['unreadCount'] = previousUnread;
    } else {
      json['unreadCount'] = previousUnread + 1;
    }
    debugPrint('📋 upsert chat=$id open=${_isChatOpen(id)} '
        'seen=$alreadySeen fromMe=$fromMe unread=${json['unreadCount']}');

    final chat = ConversationModel.fromJson(json);
    if (i >= 0) allConversations.removeAt(i);
    allConversations.insert(0, chat);
    _recountUnread();
  }

  static bool _isChatOpen(String chatId) =>
      Get.isRegistered<ChatDetailScreenController>() &&
      Get.find<ChatDetailScreenController>().conversation.id == chatId;

  void _replaceAll(List list) {
    final parsed = list
        .whereType<Map>()
        .map((e) => ConversationModel.fromJson(Map<String, dynamic>.from(e)))
        .where((c) => c.id.isNotEmpty)
        .toList();
    allConversations.assignAll(parsed);
    _recountUnread();
  }

  void _readCounts(Map<String, dynamic> map) {
    if (map['unreadChatsCount'] is num) {
      unreadChatsCount.value = (map['unreadChatsCount'] as num).toInt();
    }
    if (map['totalUnreadMessages'] is num) {
      totalUnreadMessages.value = (map['totalUnreadMessages'] as num).toInt();
    }
  }

  void _recountUnread() {
    unreadChatsCount.value =
        allConversations.where((c) => c.unreadCount > 0).length;
    totalUnreadMessages.value =
        allConversations.fold(0, (sum, c) => sum + c.unreadCount);
  }

  Future<void> fetchChats({bool silent = false}) async {
    if (!silent) isLoading.value = true;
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
    // Refresh on back happens in refreshAfterChat (called from the chat
    // screen's onClose), so it waits for the mark-read call first.
    await Get.toNamed(AppRoutes.chatDetailScreen, arguments: conversation);
  }

  /// After leaving a chat: wait for any pending mark-read, reload quietly,
  /// and make sure the chat just viewed shows no unread badge.
  /// Last time each chat was on screen. A socket event that arrives late
  /// (after the chat was closed) for a message older than this must not
  /// bring the unread badge back.
  final Map<String, DateTime> _seenUntil = {};

  Future<void> refreshAfterChat(String chatId) async {
    _seenUntil[chatId] = DateTime.now().toUtc();
    debugPrint('📋 refreshAfterChat chat=$chatId');
    _markReadLocally(chatId);
    await (ChatDetailScreenController.pendingMarkRead ?? Future<void>.value());
    ChatDetailScreenController.pendingMarkRead = null;
    await fetchChats(silent: true);
    _markReadLocally(chatId);
  }

  void _markReadLocally(String chatId) {
    final i = allConversations.indexWhere((c) => c.id == chatId);
    if (i < 0 || allConversations[i].unreadCount == 0) return;
    allConversations[i] = allConversations[i].copyWith(unreadCount: 0);
    _recountUnread();
  }

  @override
  void onClose() {
    SocketService.offUserEvent(SocketEvents.chatListUpdate, _onChatListUpdate);
    searchController.dispose();
    super.onClose();
  }
}
