import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:client/core/constants/app_constants.dart';

/// Envelope used for all WebSocket messages.
class WsEnvelope {
  final String type;
  final Map<String, dynamic> payload;
  final int timestamp;

  WsEnvelope({required this.type, required this.payload, int? timestamp})
      : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

  factory WsEnvelope.fromJson(Map<String, dynamic> json) {
    return WsEnvelope(
      type: json['type'] as String,
      payload: json['payload'] is String
          ? jsonDecode(json['payload'] as String) as Map<String, dynamic>
          : json['payload'] as Map<String, dynamic>,
      timestamp: json['timestamp'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'payload': payload,
        'timestamp': timestamp,
      };
}

/// WebSocket client for real-time messaging.
class WebSocketService {
  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  String? _token;
  bool _intentionalClose = false;

  final _messageController = StreamController<WsEnvelope>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  /// Stream of incoming messages.
  Stream<WsEnvelope> get messages => _messageController.stream;

  /// Stream of connection state changes.
  Stream<bool> get connectionState => _connectionController.stream;

  bool get isConnected => _channel != null;

  /// Connect to the WebSocket server with the given auth token.
  void connect(String token) {
    _token = token;
    _intentionalClose = false;
    _doConnect();
  }

  void _doConnect() {
    if (_token == null) return;

    try {
      final host = defaultTargetPlatform == TargetPlatform.android
          ? AppConstants.serverHost
          : AppConstants.serverHostDesktop;
      final uri = Uri.parse(
          'ws://$host:${AppConstants.wsPort}/ws?token=$_token');

      _channel = WebSocketChannel.connect(uri);
      _connectionController.add(true);

      _channel!.stream.listen(
        (data) {
          try {
            final json = jsonDecode(data as String) as Map<String, dynamic>;
            _messageController.add(WsEnvelope.fromJson(json));
          } catch (e) {
            debugPrint('WS parse error: $e');
          }
        },
        onDone: () {
          _connectionController.add(false);
          if (!_intentionalClose) {
            _scheduleReconnect();
          }
        },
        onError: (error) {
          debugPrint('WS error: $error');
          _connectionController.add(false);
          if (!_intentionalClose) {
            _scheduleReconnect();
          }
        },
      );
    } catch (e) {
      debugPrint('WS connect error: $e');
      _connectionController.add(false);
      _scheduleReconnect();
    }
  }

  /// Send a message through WebSocket.
  void send(WsEnvelope envelope) {
    if (_channel == null) return;
    _channel!.sink.add(jsonEncode(envelope.toJson()));
  }

  /// Send a chat message.
  void sendMessage({
    required String messageId,
    required String receiverId,
    required String content,
    String type = 'text',
    String? groupId,
  }) {
    send(WsEnvelope(
      type: 'ENCRYPTED_MSG',
      payload: {
        'message_id': messageId,
        'receiver_id': receiverId,
        'content': content,
        'type': type,
        'group_id': ?groupId,
      },
    ));
  }

  /// Send typing indicator.
  void sendTyping({required String conversationId, required bool isTyping}) {
    send(WsEnvelope(
      type: 'TYPING',
      payload: {
        'conversation_id': conversationId,
        'is_typing': isTyping,
      },
    ));
  }

  /// Disconnect from the server.
  void disconnect() {
    _intentionalClose = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _connectionController.add(false);
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      debugPrint('WS reconnecting...');
      _doConnect();
    });
  }

  /// Dispose all resources.
  void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
  }
}
