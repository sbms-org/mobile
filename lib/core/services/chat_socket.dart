import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../auth/auth_api.dart';
import '../config/app_config.dart';
import '../utils/logger.dart';
import 'secure_storage_service.dart';

/// One realtime event received from the API gateway.
class ChatEvent {
  final String name;
  final dynamic data;

  const ChatEvent(this.name, this.data);

  Map<String, dynamic> get map =>
      data is Map ? Map<String, dynamic>.from(data as Map) : const {};
}

/// Authenticated Socket.IO client for chat.
///
/// The REST API remains authoritative. This class only carries events and
/// request/ack round-trips; callers fall back to HTTP whenever the socket is
/// disconnected. The access token is re-read on every (re)connect, so an
/// expired token is replaced by the regular refresh flow automatically.
class ChatSocket {
  ChatSocket._();

  static final ChatSocket instance = ChatSocket._();

  io.Socket? _socket;
  Future<void>? _opening;
  final StreamController<ChatEvent> _events =
      StreamController<ChatEvent>.broadcast();
  final ValueNotifier<bool> connected = ValueNotifier<bool>(false);

  Stream<ChatEvent> get events => _events.stream;

  String get _url =>
      AppConfig.baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

  Future<void> connect() {
    final existing = _socket;
    if (existing != null) {
      if (!existing.connected) existing.connect();
      return Future<void>.value();
    }
    return _opening ??= _open().whenComplete(() => _opening = null);
  }

  Future<void> _open() async {
    final token = await SecureStorageService.getAccessToken();
    if (token == null || token.isEmpty) return;

    final socket = io.io(
      _url,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setPath('/socket.io')
          .enableReconnection()
          .setReconnectionAttempts(1 << 30)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(10000)
          .setTimeout(15000)
          .enableForceNew()
          .setAuthFn((callback) async {
            final current = await SecureStorageService.getAccessToken();
            callback({'token': current ?? ''});
          })
          .build(),
    );
    _socket = socket;

    socket.onConnect((_) {
      connected.value = true;
      _emit('connect', null);
    });
    socket.onDisconnect((_) {
      connected.value = false;
      _emit('disconnect', null);
    });
    socket.onConnectError((error) {
      connected.value = false;
      AppLogger.w('Chat socket connection error: $error');
      _emit('connect_error', error.toString());
    });

    // The server disconnects an expired/revoked session. Refresh through the
    // HTTP client (which rotates the token on 401) and reconnect.
    socket.on('auth:expired', (_) async {
      try {
        await AuthApi.instance.me();
      } catch (_) {
        // A revoked session cannot refresh; the app's normal 401 flow handles it.
      }
      if (!identical(_socket, socket)) return;
      // The server closes the connection; force a clean reconnect with the
      // refreshed token instead of relying on the disconnect timing.
      socket.disconnect();
      socket.connect();
    });

    for (final name in const [
      'message:new',
      'message:updated',
      'message:deleted',
      'conversation:read',
      'typing',
      'notification:new',
    ]) {
      socket.on(name, (data) => _emit(name, data));
    }
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
    connected.value = false;
  }

  void join(String conversationId) {
    _socket?.emit('conversation:join', {'conversation_id': conversationId});
  }

  void leave(String conversationId) {
    _socket?.emit('conversation:leave', {'conversation_id': conversationId});
  }

  void typing(String conversationId, bool isTyping) {
    if (_socket?.connected != true) return;
    _socket?.emit('typing', {
      'conversation_id': conversationId,
      'is_typing': isTyping,
    });
  }

  /// Fire an event and wait for the server acknowledgement. Returns
  /// `{ok:false, offline:true}` when the socket is not connected, and
  /// `{ok:false, timeout:true}` when the acknowledgement does not arrive in
  /// time, so callers can choose between a REST fallback and an error.
  Future<Map<String, dynamic>?> request(
    String event,
    Map<String, dynamic> payload, {
    Duration timeout = const Duration(seconds: 12),
  }) {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      return Future<Map<String, dynamic>?>.value({'ok': false, 'offline': true});
    }
    final completer = Completer<Map<String, dynamic>?>();
    Timer? timer;

    void finish(Map<String, dynamic>? value) {
      timer?.cancel();
      if (!completer.isCompleted) completer.complete(value);
    }

    timer = Timer(timeout, () => finish({'ok': false, 'timeout': true}));
    try {
      socket.emitWithAck(event, payload, ack: (dynamic data) {
        finish(data is Map ? Map<String, dynamic>.from(data) : null);
      });
    } catch (error) {
      AppLogger.w('Chat request failed: $error');
      finish(null);
    }
    return completer.future;
  }

  void _emit(String name, dynamic data) {
    if (!_events.isClosed) _events.add(ChatEvent(name, data));
  }
}
