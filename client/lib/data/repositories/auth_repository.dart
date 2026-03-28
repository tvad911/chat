import 'package:client/data/local/secure_storage.dart';
import 'package:client/data/remote/api_client.dart';
import 'package:client/domain/entities/user.dart';

/// Authentication repository — handles login, register, and session management.
class AuthRepository {
  final ApiClient _api;
  final SecureStorageService _storage;
  User? _currentUser;

  AuthRepository({
    required ApiClient api,
    required SecureStorageService storage,
  })  : _api = api,
        _storage = storage;

  User? get currentUser => _currentUser;

  /// Register a new user.
  Future<User> register({
    required String username,
    required String password,
    required String displayName,
  }) async {
    final response = await _api.post('/api/auth/register', {
      'username': username,
      'password': password,
      'display_name': displayName,
    });

    final user = User(
      id: response['user_id'] as String,
      username: username,
      displayName: displayName,
    );

    // Auto-login after register
    if (response.containsKey('access_token')) {
      await _saveSession(response, username, displayName);
      _currentUser = user;
    }

    return user;
  }

  /// Login with username and password.
  Future<User> login({
    required String username,
    required String password,
  }) async {
    final response = await _api.post('/api/auth/login', {
      'username': username,
      'password': password,
    });

    await _saveSession(response, username, response['display_name'] as String? ?? username);

    _currentUser = User(
      id: response['user_id'] as String,
      username: username,
      displayName: response['display_name'] as String? ?? username,
    );

    return _currentUser!;
  }

  /// Try to restore session from secure storage.
  Future<User?> restoreSession() async {
    final hasSession = await _storage.hasSession();
    if (!hasSession) return null;

    final token = await _storage.getAccessToken();
    if (token == null) return null;

    _api.setToken(token);

    final userId = await _storage.getUserId();
    final username = await _storage.getUsername();
    final displayName = await _storage.getDisplayName();

    if (userId == null || username == null) {
      await _storage.clearAll();
      return null;
    }

    _currentUser = User(
      id: userId,
      username: username,
      displayName: displayName ?? username,
    );

    return _currentUser;
  }

  /// Logout and clear all stored data.
  Future<void> logout() async {
    _api.clearToken();
    await _storage.clearAll();
    _currentUser = null;
  }

  Future<void> _saveSession(
    Map<String, dynamic> response,
    String username,
    String displayName,
  ) async {
    final accessToken = response['access_token'] as String;
    final refreshToken = response['refresh_token'] as String? ?? '';

    _api.setToken(accessToken);
    await _storage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await _storage.saveUserInfo(
      userId: response['user_id'] as String,
      username: username,
      displayName: displayName,
    );
  }
}
