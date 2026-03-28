import 'dart:convert';
import 'dart:typed_data';

import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';

/// Wrapper around libsignal_protocol_dart for X3DH + Double Ratchet.
class SignalProtocol {
  /// Generate a new identity key pair.
  static IdentityKeyPair generateIdentityKeyPair() {
    return KeyHelper.generateIdentityKeyPair();
  }

  /// Generate a registration ID.
  static int generateRegistrationId() {
    return KeyHelper.generateRegistrationId(false);
  }

  /// Generate a signed pre-key.
  static SignedPreKeyRecord generateSignedPreKey(
    IdentityKeyPair identityKeyPair,
    int signedPreKeyId,
  ) {
    return KeyHelper.generateSignedPreKey(identityKeyPair, signedPreKeyId);
  }

  /// Generate a batch of one-time pre-keys.
  static List<PreKeyRecord> generatePreKeys(int start, int count) {
    return KeyHelper.generatePreKeys(start, count);
  }

  /// Build a session from a retrieved pre-key bundle.
  static Future<void> buildSession({
    required SessionStore sessionStore,
    required PreKeyStore preKeyStore,
    required SignedPreKeyStore signedPreKeyStore,
    required IdentityKeyStore identityKeyStore,
    required SignalProtocolAddress remoteAddress,
    required PreKeyBundle preKeyBundle,
  }) async {
    final sessionBuilder = SessionBuilder(
      sessionStore,
      preKeyStore,
      signedPreKeyStore,
      identityKeyStore,
      remoteAddress,
    );
    await sessionBuilder.processPreKeyBundle(preKeyBundle);
  }

  /// Encrypt a plaintext message for a remote address.
  static Future<CiphertextMessage> encrypt({
    required SessionStore sessionStore,
    required IdentityKeyStore identityKeyStore,
    required SignalProtocolAddress remoteAddress,
    required String plaintext,
  }) async {
    final cipher = SessionCipher(
      sessionStore,
      null, // preKeyStore not needed for encrypt
      null, // signedPreKeyStore not needed for encrypt
      identityKeyStore,
      remoteAddress,
    );
    return cipher.encrypt(Uint8List.fromList(utf8.encode(plaintext)));
  }

  /// Decrypt a ciphertext message from a remote address.
  static Future<String> decrypt({
    required SessionStore sessionStore,
    required PreKeyStore preKeyStore,
    required SignedPreKeyStore signedPreKeyStore,
    required IdentityKeyStore identityKeyStore,
    required SignalProtocolAddress remoteAddress,
    required CiphertextMessage ciphertext,
  }) async {
    final cipher = SessionCipher(
      sessionStore,
      preKeyStore,
      signedPreKeyStore,
      identityKeyStore,
      remoteAddress,
    );

    Uint8List decrypted;
    if (ciphertext.getType() == CiphertextMessage.prekeyType) {
      decrypted = await cipher.decrypt(
        PreKeySignalMessage(ciphertext.serialize()),
      );
    } else {
      decrypted = await cipher.decryptFromSignal(
        SignalMessage.fromSerialized(ciphertext.serialize()),
      );
    }

    return utf8.decode(decrypted);
  }
}
