import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:uuid/uuid.dart';
import 'package:client/crypto/session_manager.dart';
import 'package:client/data/remote/api_client.dart';
import 'package:client/data/remote/websocket_service.dart';

/// Decrypted message payload ready for the upper layers.
class DecryptedMessage {
  final String messageId;
  final String senderId;
  final String conversationId;
  final String plaintext;
  final DateTime timestamp;

  const DecryptedMessage({
    required this.messageId,
    required this.senderId,
    required this.conversationId,
    required this.plaintext,
    required this.timestamp,
  });
}

/// Service sitting between ChatRepository and WebSocket.
/// Handles all Signal Protocol encrypt/decrypt operations.
class EncryptedChatService {
  final SessionManager _sessionManager;
  final WebSocketService _ws;
  final ApiClient _api;
  final _uuid = const Uuid();

  final _decryptedController = StreamController<DecryptedMessage>.broadcast();
  StreamSubscription<WsEnvelope>? _wsSub;

  /// Stream of successfully decrypted incoming messages.
  Stream<DecryptedMessage> get decryptedMessages => _decryptedController.stream;

  EncryptedChatService({
    required SessionManager sessionManager,
    required WebSocketService ws,
    required ApiClient api,
  })  : _sessionManager = sessionManager,
        _ws = ws,
        _api = api;

  /// Start listening for incoming encrypted messages on the WebSocket.
  void startListening() {
    _wsSub?.cancel();
    _wsSub = _ws.messages.listen(_handleIncoming);
  }

  /// Encrypt plaintext and send via WebSocket.
  Future<String> encryptAndSend({
    required String recipientId,
    required String conversationId,
    required String plaintext,
  }) async {
    // Auto-establish session if needed
    final hasSession = await _sessionManager.hasSession(recipientId);
    if (!hasSession) {
      await _fetchAndEstablishSession(recipientId);
    }

    // Encrypt
    final ciphertext = await _sessionManager.encryptMessage(
      remoteUserId: recipientId,
      plaintext: plaintext,
    );

    final messageId = _uuid.v4();
    final serialized = ciphertext.serialize();

    // Send via WebSocket
    _ws.send(WsEnvelope(
      type: 'ENCRYPTED_MSG',
      payload: {
        'message_id': messageId,
        'receiver_id': recipientId,
        'conversation_id': conversationId,
        'ciphertext': base64Encode(serialized),
        'ciphertext_type': ciphertext.getType(),
      },
    ));

    return messageId;
  }

  /// Handle incoming WebSocket messages — decrypt ENCRYPTED_MSG envelopes.
  Future<void> _handleIncoming(WsEnvelope envelope) async {
    if (envelope.type != 'ENCRYPTED_MSG') return;

    try {
      final payload = envelope.payload;
      final senderId = payload['sender_id'] as String? ?? '';
      final conversationId = payload['conversation_id'] as String? ?? senderId;
      final ciphertextB64 = payload['ciphertext'] as String? ?? '';
      final ciphertextType = payload['ciphertext_type'] as int? ?? 0;
      final messageId = payload['message_id'] as String? ?? _uuid.v4();

      if (ciphertextB64.isEmpty || senderId.isEmpty) return;

      final ciphertextBytes = base64Decode(ciphertextB64);

      // Reconstruct CiphertextMessage based on type
      CiphertextMessage ciphertext;
      if (ciphertextType == CiphertextMessage.prekeyType) {
        ciphertext = PreKeySignalMessage(Uint8List.fromList(ciphertextBytes));
      } else {
        ciphertext = SignalMessage.fromSerialized(
          Uint8List.fromList(ciphertextBytes),
        );
      }

      // Decrypt
      final plaintext = await _sessionManager.decryptMessage(
        remoteUserId: senderId,
        ciphertext: ciphertext,
      );

      _decryptedController.add(DecryptedMessage(
        messageId: messageId,
        senderId: senderId,
        conversationId: conversationId,
        plaintext: plaintext,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          envelope.timestamp * 1000,
        ),
      ));
    } catch (e) {
      debugPrint('E2EE decrypt error: $e');
    }
  }

  /// Fetch remote user's pre-key bundle from server and establish session.
  Future<void> _fetchAndEstablishSession(String remoteUserId) async {
    try {
      final response = await _api.get('/api/prekeys/$remoteUserId');

      // Parse the pre-key bundle from server response
      final bundle = _parsePreKeyBundle(response);
      await _sessionManager.establishSession(
        remoteUserId: remoteUserId,
        remoteDeviceId: 1,
        preKeyBundle: bundle,
      );
    } catch (e) {
      debugPrint('Failed to establish session with $remoteUserId: $e');
      rethrow;
    }
  }

  /// Parse server pre-key bundle response into libsignal PreKeyBundle.
  PreKeyBundle _parsePreKeyBundle(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    final registrationId = data['registration_id'] as int;
    final deviceId = data['device_id'] as int? ?? 1;

    // Identity key
    final identityKeyBytes = base64Decode(data['identity_key'] as String);
    final identityKey = IdentityKey.fromBytes(
      Uint8List.fromList(identityKeyBytes),
      0,
    );

    // Signed pre-key
    final signedPreKeyId = data['signed_pre_key_id'] as int;
    final signedPreKeyPublicBytes = base64Decode(
      data['signed_pre_key_public'] as String,
    );
    final signedPreKeySignature = base64Decode(
      data['signed_pre_key_signature'] as String,
    );
    final signedPreKeyPublic = Curve25519().decodePoint(
      Uint8List.fromList(signedPreKeyPublicBytes),
      0,
    );

    // One-time pre-key (optional — server may have run out)
    final preKeyId = data['pre_key_id'] as int?;
    final preKeyPublicB64 = data['pre_key_public'] as String?;
    ECPublicKey? preKeyPublic;
    if (preKeyPublicB64 != null && preKeyPublicB64.isNotEmpty) {
      final preKeyBytes = base64Decode(preKeyPublicB64);
      preKeyPublic = Curve25519().decodePoint(
        Uint8List.fromList(preKeyBytes),
        0,
      );
    }

    return PreKeyBundle(
      registrationId,
      deviceId,
      preKeyId ?? 0,
      preKeyPublic,
      signedPreKeyId,
      signedPreKeyPublic,
      Uint8List.fromList(signedPreKeySignature),
      identityKey,
    );
  }

  /// Stop listening and release resources.
  void dispose() {
    _wsSub?.cancel();
    _decryptedController.close();
  }
}
