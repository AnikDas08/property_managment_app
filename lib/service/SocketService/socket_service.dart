import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../constant/app_api_url.dart';
import '../../screens/BaseScreen/NotificationScreen/controller/notification_controller.dart';
import '../storage/storage_services.dart';

typedef SocketHandler = void Function(dynamic data);

/// Backend events. Every one is per user: `<event>::<userId>`.
class SocketEvents {
  SocketEvents._();
  static const String notification = 'send-notification';
  static const String chatListUpdate = 'chatListUpdate';
  static const String newMessage = 'newMessage';
}

/// Single app-wide Socket.IO connection.
///
/// - [connect] after login / on app start when a token exists.
/// - [disconnect] on logout (called from StorageServices.logout).
/// - Screens use [onUserEvent] / [offUserEvent]. Handlers are kept in a
///   registry, so a screen may register before the socket has finished
///   connecting; they are attached as soon as it is ready.
class SocketService {
  SocketService._();

  static io.Socket? _socket;
  static String _userId = '';
  static final Map<String, List<SocketHandler>> _userHandlers = {};

  static final RxBool isConnected = false.obs;

  static io.Socket? get socket => _socket;
  static String get userId => _userId;

  static String _eventFor(String base) => '$base::$_userId';

  /// Opens the connection (no-op when already connected/connecting).
  static Future<void> connect() async {
    final token = StorageServices.token.isNotEmpty
        ? StorageServices.token
        : await StorageServices.instance.getToken();
    if (token.isEmpty) {
      debugPrint('🔌 Socket: no token, skip connect');
      return;
    }

    if (_socket != null) {
      if (!_socket!.connected) _socket!.connect();
      return;
    }

    _userId = await _loadUserId();
    if (_socket != null) return; // another connect() won the race

    _socket = io.io(
      AppApiUrl.socket,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!
      ..onConnect((_) {
        isConnected.value = true;
        debugPrint('✅ Socket connected: ${_socket?.id} (user=$_userId)');
      })
      ..onDisconnect((reason) {
        isConnected.value = false;
        debugPrint('❌ Socket disconnected: $reason');
      })
      ..onConnectError((e) => debugPrint('⚠️ Socket connect error: $e'))
      ..onError((e) => debugPrint('⚠️ Socket error: $e'))
      ..onReconnect((_) => debugPrint('🔄 Socket reconnected'));

    _attachUserEvents();

    debugPrint('🔌 Socket connecting → ${AppApiUrl.socket}');
    _socket!.connect();
  }

  static void _attachUserEvents() {
    if (_socket == null || _userId.isEmpty) {
      debugPrint('⚠️ Socket: no userId, user events not attached');
      return;
    }

    // App-wide: notification badge / list refresh.
    _socket!.on(_eventFor(SocketEvents.notification), (data) {
      debugPrint('🔔 Socket notification: $data');
      NotificationController.onSocketNotification(data);
    });

    _userHandlers.forEach((base, handlers) {
      for (final h in handlers) {
        _socket!.on(_eventFor(base), h);
      }
    });
    debugPrint('👂 Socket listening for user $_userId: '
        '${[SocketEvents.notification, ..._userHandlers.keys].join(', ')}');
  }

  /// Listen to `<base>::<userId>`. Safe to call before [connect] finishes.
  static void onUserEvent(String base, SocketHandler handler) {
    final list = _userHandlers.putIfAbsent(base, () => []);
    if (list.contains(handler)) return;
    list.add(handler);
    if (_socket != null && _userId.isNotEmpty) {
      _socket!.on(_eventFor(base), handler);
    }
  }

  static void offUserEvent(String base, SocketHandler handler) {
    _userHandlers[base]?.remove(handler);
    if (_userHandlers[base]?.isEmpty == true) _userHandlers.remove(base);
    if (_socket != null && _userId.isNotEmpty) {
      _socket!.off(_eventFor(base), handler);
    }
  }

  static void emit(String event, [dynamic data]) {
    _socket?.emit(event, data);
  }

  /// Closes the connection. Screen handlers stay registered and are
  /// re-attached on the next [connect].
  static void disconnect() {
    if (_socket == null) return;
    _socket!
      ..clearListeners()
      ..disconnect()
      ..dispose();
    _socket = null;
    _userId = '';
    isConnected.value = false;
    debugPrint('🔌 Socket closed');
  }

  static Future<String> _loadUserId() async {
    final data = await StorageServices.instance.getLogDedData();
    final nested = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : null;
    return (data['_id'] ?? data['id'] ?? nested?['_id'] ?? nested?['id'] ?? '')
        .toString();
  }
}

/// Socket payloads are sometimes wrapped (`{data: {...}}`, `{message: {...}}`).
Map<String, dynamic>? socketMap(dynamic data, [List<String> keys = const []]) {
  if (data is! Map) return null;
  final map = Map<String, dynamic>.from(data);
  for (final k in keys) {
    if (map[k] is Map) return Map<String, dynamic>.from(map[k] as Map);
  }
  return map;
}
