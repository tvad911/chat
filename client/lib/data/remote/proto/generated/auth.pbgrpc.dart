// This is a generated file - do not edit.
//
// Generated from auth.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'auth.pb.dart' as $0;

export 'auth.pb.dart';

@$pb.GrpcServiceName('goshield.auth.AuthService')
class AuthServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  AuthServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.RegisterResponse> register(
    $0.RegisterRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$register, request, options: options);
  }

  $grpc.ResponseFuture<$0.LoginStep1Response> loginStep1(
    $0.LoginStep1Request request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$loginStep1, request, options: options);
  }

  $grpc.ResponseFuture<$0.LoginStep2Response> loginStep2(
    $0.LoginStep2Request request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$loginStep2, request, options: options);
  }

  $grpc.ResponseFuture<$0.TokenResponse> verify2FA(
    $0.Verify2FARequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$verify2FA, request, options: options);
  }

  $grpc.ResponseFuture<$0.Setup2FAResponse> setup2FA(
    $0.Setup2FARequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setup2FA, request, options: options);
  }

  $grpc.ResponseFuture<$0.TokenResponse> refreshToken(
    $0.RefreshTokenRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$refreshToken, request, options: options);
  }

  // method descriptors

  static final _$register =
      $grpc.ClientMethod<$0.RegisterRequest, $0.RegisterResponse>(
          '/goshield.auth.AuthService/Register',
          ($0.RegisterRequest value) => value.writeToBuffer(),
          $0.RegisterResponse.fromBuffer);
  static final _$loginStep1 =
      $grpc.ClientMethod<$0.LoginStep1Request, $0.LoginStep1Response>(
          '/goshield.auth.AuthService/LoginStep1',
          ($0.LoginStep1Request value) => value.writeToBuffer(),
          $0.LoginStep1Response.fromBuffer);
  static final _$loginStep2 =
      $grpc.ClientMethod<$0.LoginStep2Request, $0.LoginStep2Response>(
          '/goshield.auth.AuthService/LoginStep2',
          ($0.LoginStep2Request value) => value.writeToBuffer(),
          $0.LoginStep2Response.fromBuffer);
  static final _$verify2FA =
      $grpc.ClientMethod<$0.Verify2FARequest, $0.TokenResponse>(
          '/goshield.auth.AuthService/Verify2FA',
          ($0.Verify2FARequest value) => value.writeToBuffer(),
          $0.TokenResponse.fromBuffer);
  static final _$setup2FA =
      $grpc.ClientMethod<$0.Setup2FARequest, $0.Setup2FAResponse>(
          '/goshield.auth.AuthService/Setup2FA',
          ($0.Setup2FARequest value) => value.writeToBuffer(),
          $0.Setup2FAResponse.fromBuffer);
  static final _$refreshToken =
      $grpc.ClientMethod<$0.RefreshTokenRequest, $0.TokenResponse>(
          '/goshield.auth.AuthService/RefreshToken',
          ($0.RefreshTokenRequest value) => value.writeToBuffer(),
          $0.TokenResponse.fromBuffer);
}

@$pb.GrpcServiceName('goshield.auth.AuthService')
abstract class AuthServiceBase extends $grpc.Service {
  $core.String get $name => 'goshield.auth.AuthService';

  AuthServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.RegisterRequest, $0.RegisterResponse>(
        'Register',
        register_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RegisterRequest.fromBuffer(value),
        ($0.RegisterResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.LoginStep1Request, $0.LoginStep1Response>(
        'LoginStep1',
        loginStep1_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.LoginStep1Request.fromBuffer(value),
        ($0.LoginStep1Response value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.LoginStep2Request, $0.LoginStep2Response>(
        'LoginStep2',
        loginStep2_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.LoginStep2Request.fromBuffer(value),
        ($0.LoginStep2Response value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Verify2FARequest, $0.TokenResponse>(
        'Verify2FA',
        verify2FA_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Verify2FARequest.fromBuffer(value),
        ($0.TokenResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Setup2FARequest, $0.Setup2FAResponse>(
        'Setup2FA',
        setup2FA_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Setup2FARequest.fromBuffer(value),
        ($0.Setup2FAResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RefreshTokenRequest, $0.TokenResponse>(
        'RefreshToken',
        refreshToken_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RefreshTokenRequest.fromBuffer(value),
        ($0.TokenResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.RegisterResponse> register_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RegisterRequest> $request) async {
    return register($call, await $request);
  }

  $async.Future<$0.RegisterResponse> register(
      $grpc.ServiceCall call, $0.RegisterRequest request);

  $async.Future<$0.LoginStep1Response> loginStep1_Pre($grpc.ServiceCall $call,
      $async.Future<$0.LoginStep1Request> $request) async {
    return loginStep1($call, await $request);
  }

  $async.Future<$0.LoginStep1Response> loginStep1(
      $grpc.ServiceCall call, $0.LoginStep1Request request);

  $async.Future<$0.LoginStep2Response> loginStep2_Pre($grpc.ServiceCall $call,
      $async.Future<$0.LoginStep2Request> $request) async {
    return loginStep2($call, await $request);
  }

  $async.Future<$0.LoginStep2Response> loginStep2(
      $grpc.ServiceCall call, $0.LoginStep2Request request);

  $async.Future<$0.TokenResponse> verify2FA_Pre($grpc.ServiceCall $call,
      $async.Future<$0.Verify2FARequest> $request) async {
    return verify2FA($call, await $request);
  }

  $async.Future<$0.TokenResponse> verify2FA(
      $grpc.ServiceCall call, $0.Verify2FARequest request);

  $async.Future<$0.Setup2FAResponse> setup2FA_Pre($grpc.ServiceCall $call,
      $async.Future<$0.Setup2FARequest> $request) async {
    return setup2FA($call, await $request);
  }

  $async.Future<$0.Setup2FAResponse> setup2FA(
      $grpc.ServiceCall call, $0.Setup2FARequest request);

  $async.Future<$0.TokenResponse> refreshToken_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RefreshTokenRequest> $request) async {
    return refreshToken($call, await $request);
  }

  $async.Future<$0.TokenResponse> refreshToken(
      $grpc.ServiceCall call, $0.RefreshTokenRequest request);
}
