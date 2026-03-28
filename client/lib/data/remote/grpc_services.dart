import 'package:grpc/grpc.dart';
import 'package:client/data/remote/grpc_channel.dart';
import 'package:client/data/remote/proto/generated/auth.pbgrpc.dart';
import 'package:client/data/remote/proto/generated/prekey.pbgrpc.dart';
import 'package:client/data/remote/proto/generated/user.pbgrpc.dart';
import 'package:client/data/remote/proto/generated/file.pbgrpc.dart';
import 'package:client/data/remote/proto/generated/group.pbgrpc.dart';

/// Centralized gRPC service client container.
/// Provides typed stubs for all server services via a shared [GrpcChannel].
class GrpcServices {
  final GrpcChannel _grpcChannel;

  late final AuthServiceClient auth;
  late final PreKeyServiceClient preKey;
  late final UserServiceClient user;
  late final FileServiceClient file;
  late final GroupServiceClient group;

  GrpcServices({required GrpcChannel grpcChannel}) : _grpcChannel = grpcChannel {
    auth = AuthServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    preKey = PreKeyServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    user = UserServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    file = FileServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    group = GroupServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
  }

  /// Update auth token across all stubs (re-create stubs with new options).
  void updateToken(String token) {
    _grpcChannel.setToken(token);
    // Re-create stubs with updated CallOptions
    auth = AuthServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    preKey = PreKeyServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    user = UserServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    file = FileServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
    group = GroupServiceClient(
      _grpcChannel.channel,
      options: _grpcChannel.callOptions,
    );
  }

  /// Clear auth and shutdown channel.
  Future<void> dispose() async {
    _grpcChannel.clearToken();
    await _grpcChannel.shutdown();
  }
}
