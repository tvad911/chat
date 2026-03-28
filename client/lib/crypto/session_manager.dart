import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:client/crypto/key_manager.dart';
import 'package:client/crypto/signal_protocol.dart';

/// Manages per-contact E2EE sessions using the Signal Protocol.
/// Wraps in-memory Signal stores and delegates key lifecycle to [KeyManager].
class SessionManager {
  final KeyManager _keyManager;

  final InMemorySessionStore _sessionStore = InMemorySessionStore();
  final InMemoryPreKeyStore _preKeyStore = InMemoryPreKeyStore();
  final InMemorySignedPreKeyStore _signedPreKeyStore =
      InMemorySignedPreKeyStore();
  late final InMemoryIdentityKeyStore _identityKeyStore;

  bool _initialized = false;

  SessionManager({required KeyManager keyManager}) : _keyManager = keyManager;

  /// Must be called once after construction.
  /// Initializes KeyManager and populates Signal stores with local keys.
  Future<void> initialize() async {
    if (_initialized) return;

    await _keyManager.initialize();

    _identityKeyStore = InMemoryIdentityKeyStore(
      _keyManager.identityKeyPair,
      _keyManager.registrationId,
    );

    // Generate and store initial signed pre-key
    final spk = await _keyManager.generateSignedPreKey();
    await _signedPreKeyStore.storeSignedPreKey(spk.id, spk);

    // Generate and store initial batch of one-time pre-keys
    final preKeys = await _keyManager.generateOneTimePreKeys(100);
    for (final pk in preKeys) {
      await _preKeyStore.storePreKey(pk.id, pk);
    }

    _initialized = true;
  }

  /// Identity key pair for registration / pre-key bundle uploads.
  IdentityKeyPair get identityKeyPair => _keyManager.identityKeyPair;
  int get registrationId => _keyManager.registrationId;

  /// Store a locally generated pre-key for incoming session establishment.
  Future<void> storePreKey(PreKeyRecord preKey) async {
    await _preKeyStore.storePreKey(preKey.id, preKey);
  }

  /// Store a locally generated signed pre-key.
  Future<void> storeSignedPreKey(SignedPreKeyRecord signedPreKey) async {
    await _signedPreKeyStore.storeSignedPreKey(signedPreKey.id, signedPreKey);
  }

  /// Establish a new session with a remote contact using their pre-key bundle.
  Future<void> establishSession({
    required String remoteUserId,
    required int remoteDeviceId,
    required PreKeyBundle preKeyBundle,
  }) async {
    final address = SignalProtocolAddress(remoteUserId, remoteDeviceId);
    await SignalProtocol.buildSession(
      sessionStore: _sessionStore,
      preKeyStore: _preKeyStore,
      signedPreKeyStore: _signedPreKeyStore,
      identityKeyStore: _identityKeyStore,
      remoteAddress: address,
      preKeyBundle: preKeyBundle,
    );
  }

  /// Check if a session exists with a remote contact.
  Future<bool> hasSession(String remoteUserId, {int deviceId = 1}) async {
    final address = SignalProtocolAddress(remoteUserId, deviceId);
    return _sessionStore.containsSession(address);
  }

  /// Encrypt a message for a remote contact.
  Future<CiphertextMessage> encryptMessage({
    required String remoteUserId,
    int deviceId = 1,
    required String plaintext,
  }) async {
    final address = SignalProtocolAddress(remoteUserId, deviceId);
    return SignalProtocol.encrypt(
      sessionStore: _sessionStore,
      identityKeyStore: _identityKeyStore,
      remoteAddress: address,
      plaintext: plaintext,
    );
  }

  /// Decrypt a message from a remote contact.
  /// Handles both PreKeySignalMessage (first message) and SignalMessage.
  Future<String> decryptMessage({
    required String remoteUserId,
    int deviceId = 1,
    required CiphertextMessage ciphertext,
  }) async {
    final address = SignalProtocolAddress(remoteUserId, deviceId);
    return SignalProtocol.decrypt(
      sessionStore: _sessionStore,
      preKeyStore: _preKeyStore,
      signedPreKeyStore: _signedPreKeyStore,
      identityKeyStore: _identityKeyStore,
      remoteAddress: address,
      ciphertext: ciphertext,
    );
  }
}
