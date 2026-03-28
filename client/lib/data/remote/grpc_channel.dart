import 'package:grpc/grpc.dart';
import 'package:flutter/foundation.dart';
import 'package:client/core/constants/app_constants.dart';

/// Singleton gRPC client channel for all service stubs.
class GrpcChannel {
  ClientChannel? _channel;
  String? _accessToken;

  ClientChannel get channel {
    _channel ??= _createChannel();
    return _channel!;
  }

  /// Set auth token for metadata interceptor.
  void setToken(String token) {
    _accessToken = token;
  }

  void clearToken() {
    _accessToken = null;
  }

  /// Call options with auth metadata.
  CallOptions get callOptions => CallOptions(
    metadata: {
      if (_accessToken != null) 'authorization': 'Bearer $_accessToken',
    },
    timeout: AppConstants.receiveTimeout,
  );

  ClientChannel _createChannel() {
    final host = defaultTargetPlatform == TargetPlatform.android
        ? AppConstants.serverHost
        : AppConstants.serverHostDesktop;

    return ClientChannel(
      host,
      port: AppConstants.grpcPort,
      options: const ChannelOptions(
        credentials: ChannelCredentials.insecure(),
        // TODO: switch to TLS in production
      ),
    );
  }

  /// Graceful shutdown.
  Future<void> shutdown() async {
    await _channel?.shutdown();
    _channel = null;
  }
}
