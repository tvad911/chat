import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:client/crypto/signal_protocol.dart';

/// Manages Signal Protocol key lifecycle: generation, persistence, rotation.
class KeyManager {
  static const _identityKeyPairKey = 'signal_identity_key_pair';
  static const _registrationIdKey = 'signal_registration_id';
  static const _signedPreKeyIdKey = 'signal_signed_prekey_id';
  static const _nextPreKeyIdKey = 'signal_next_prekey_id';

  final FlutterSecureStorage _storage;

  IdentityKeyPair? _identityKeyPair;
  int? _registrationId;

  KeyManager({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Initialize key manager — loads existing keys or generates new ones.
  Future<void> initialize() async {
    final storedPair = await _storage.read(key: _identityKeyPairKey);
    if (storedPair != null) {
      _identityKeyPair = IdentityKeyPair.fromSerialized(
        base64Decode(storedPair),
      );
      final regId = await _storage.read(key: _registrationIdKey);
      _registrationId = int.tryParse(regId ?? '');
    } else {
      _identityKeyPair = SignalProtocol.generateIdentityKeyPair();
      _registrationId = SignalProtocol.generateRegistrationId();

      await _storage.write(
        key: _identityKeyPairKey,
        value: base64Encode(_identityKeyPair!.serialize()),
      );
      await _storage.write(
        key: _registrationIdKey,
        value: _registrationId.toString(),
      );
      await _storage.write(key: _signedPreKeyIdKey, value: '0');
      await _storage.write(key: _nextPreKeyIdKey, value: '0');
    }
  }

  IdentityKeyPair get identityKeyPair => _identityKeyPair!;
  int get registrationId => _registrationId!;

  /// Generate a new signed pre-key (rotated periodically).
  Future<SignedPreKeyRecord> generateSignedPreKey() async {
    final idStr = await _storage.read(key: _signedPreKeyIdKey) ?? '0';
    final id = int.parse(idStr) + 1;

    final spk = SignalProtocol.generateSignedPreKey(_identityKeyPair!, id);
    await _storage.write(key: _signedPreKeyIdKey, value: id.toString());

    return spk;
  }

  /// Generate a batch of one-time pre-keys.
  Future<List<PreKeyRecord>> generateOneTimePreKeys(int count) async {
    final startStr = await _storage.read(key: _nextPreKeyIdKey) ?? '0';
    final start = int.parse(startStr);

    final keys = SignalProtocol.generatePreKeys(start, count);
    final nextId = start + count;
    await _storage.write(key: _nextPreKeyIdKey, value: nextId.toString());

    return keys;
  }

  /// Clear all stored keys (used on logout).
  Future<void> clearKeys() async {
    await _storage.delete(key: _identityKeyPairKey);
    await _storage.delete(key: _registrationIdKey);
    await _storage.delete(key: _signedPreKeyIdKey);
    await _storage.delete(key: _nextPreKeyIdKey);
    _identityKeyPair = null;
    _registrationId = null;
  }
}
