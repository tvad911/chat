import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:client/core/constants/app_constants.dart';

/// Secure storage wrapper for auth tokens and sensitive data.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ─── Token management ─────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: AppConstants.keyAccessToken, value: accessToken);
    await _storage.write(key: AppConstants.keyRefreshToken, value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: AppConstants.keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return _storage.read(key: AppConstants.keyRefreshToken);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: AppConstants.keyAccessToken);
    await _storage.delete(key: AppConstants.keyRefreshToken);
  }

  // ─── User info ────────────────────────────────

  Future<void> saveUserInfo({
    required String userId,
    required String username,
    String? displayName,
  }) async {
    await _storage.write(key: AppConstants.keyUserId, value: userId);
    await _storage.write(key: AppConstants.keyUsername, value: username);
    if (displayName != null) {
      await _storage.write(key: AppConstants.keyDisplayName, value: displayName);
    }
  }

  Future<String?> getUserId() async {
    return _storage.read(key: AppConstants.keyUserId);
  }

  Future<String?> getUsername() async {
    return _storage.read(key: AppConstants.keyUsername);
  }

  Future<String?> getDisplayName() async {
    return _storage.read(key: AppConstants.keyDisplayName);
  }

  // ─── Clear all ────────────────────────────────

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Check if user has a valid session stored.
  Future<bool> hasSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
