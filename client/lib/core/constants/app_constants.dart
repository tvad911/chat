// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'GoShield Chat';

  // Server endpoints — change for production
  static const String serverHost = '10.0.2.2'; // Android emulator localhost
  static const String serverHostDesktop = 'localhost';
  static const int grpcPort = 50051;
  static const int wsPort = 8080;
  static const int httpPort = 8080;

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Storage keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUsername = 'username';
  static const String keyDisplayName = 'display_name';

  // Validation
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 32;
  static const int minPasswordLength = 8;
}
