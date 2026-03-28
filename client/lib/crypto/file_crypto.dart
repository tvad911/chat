import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// AES-256-GCM file encryption/decryption for E2EE file attachments.
class FileCrypto {
  static const _keySize = 32; // 256 bits
  static const _nonceSize = 12; // 96 bits for GCM
  static const _tagSize = 16; // 128 bits GCM tag

  /// Generate a random AES-256 key.
  static Uint8List generateKey() {
    final random = SecureRandom('Fortuna')
      ..seed(KeyParameter(
        Uint8List.fromList(
          List<int>.generate(32, (_) => Random.secure().nextInt(256)),
        ),
      ));
    return random.nextBytes(_keySize);
  }

  /// Encrypt data with AES-256-GCM.
  /// Returns nonce (12 bytes) + ciphertext + tag.
  static Uint8List encrypt(Uint8List plaintext, Uint8List key) {
    final nonce = _generateNonce();
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), _tagSize * 8, nonce, Uint8List(0)),
      );

    final ciphertext = Uint8List(cipher.getOutputSize(plaintext.length));
    final len = cipher.processBytes(plaintext, 0, plaintext.length, ciphertext, 0);
    cipher.doFinal(ciphertext, len);

    // Prepend nonce to output
    final result = Uint8List(nonce.length + ciphertext.length);
    result.setAll(0, nonce);
    result.setAll(nonce.length, ciphertext);
    return result;
  }

  /// Decrypt data encrypted with AES-256-GCM.
  /// Expects input format: nonce (12 bytes) + ciphertext + tag.
  static Uint8List decrypt(Uint8List encrypted, Uint8List key) {
    final nonce = encrypted.sublist(0, _nonceSize);
    final ciphertextWithTag = encrypted.sublist(_nonceSize);

    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(
          KeyParameter(key),
          _tagSize * 8,
          nonce,
          Uint8List(0),
        ),
      );

    final plaintext = Uint8List(cipher.getOutputSize(ciphertextWithTag.length));
    final len = cipher.processBytes(
      ciphertextWithTag, 0, ciphertextWithTag.length, plaintext, 0,
    );
    cipher.doFinal(plaintext, len);

    return plaintext;
  }

  static Uint8List _generateNonce() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(_nonceSize, (_) => random.nextInt(256)),
    );
  }
}
