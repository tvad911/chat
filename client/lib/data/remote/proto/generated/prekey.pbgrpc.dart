// This is a generated file - do not edit.
//
// Generated from prekey.proto.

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

import 'prekey.pb.dart' as $0;

export 'prekey.pb.dart';

@$pb.GrpcServiceName('goshield.prekey.PreKeyService')
class PreKeyServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  PreKeyServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.UploadPreKeysResponse> uploadPreKeys(
    $0.UploadPreKeysRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$uploadPreKeys, request, options: options);
  }

  $grpc.ResponseFuture<$0.PreKeyBundle> fetchPreKeyBundle(
    $0.FetchPreKeyBundleRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$fetchPreKeyBundle, request, options: options);
  }

  $grpc.ResponseFuture<$0.ReplenishPreKeysResponse> replenishPreKeys(
    $0.ReplenishPreKeysRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$replenishPreKeys, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetPreKeyCountResponse> getPreKeyCount(
    $0.GetPreKeyCountRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getPreKeyCount, request, options: options);
  }

  // method descriptors

  static final _$uploadPreKeys =
      $grpc.ClientMethod<$0.UploadPreKeysRequest, $0.UploadPreKeysResponse>(
          '/goshield.prekey.PreKeyService/UploadPreKeys',
          ($0.UploadPreKeysRequest value) => value.writeToBuffer(),
          $0.UploadPreKeysResponse.fromBuffer);
  static final _$fetchPreKeyBundle =
      $grpc.ClientMethod<$0.FetchPreKeyBundleRequest, $0.PreKeyBundle>(
          '/goshield.prekey.PreKeyService/FetchPreKeyBundle',
          ($0.FetchPreKeyBundleRequest value) => value.writeToBuffer(),
          $0.PreKeyBundle.fromBuffer);
  static final _$replenishPreKeys = $grpc.ClientMethod<
          $0.ReplenishPreKeysRequest, $0.ReplenishPreKeysResponse>(
      '/goshield.prekey.PreKeyService/ReplenishPreKeys',
      ($0.ReplenishPreKeysRequest value) => value.writeToBuffer(),
      $0.ReplenishPreKeysResponse.fromBuffer);
  static final _$getPreKeyCount =
      $grpc.ClientMethod<$0.GetPreKeyCountRequest, $0.GetPreKeyCountResponse>(
          '/goshield.prekey.PreKeyService/GetPreKeyCount',
          ($0.GetPreKeyCountRequest value) => value.writeToBuffer(),
          $0.GetPreKeyCountResponse.fromBuffer);
}

@$pb.GrpcServiceName('goshield.prekey.PreKeyService')
abstract class PreKeyServiceBase extends $grpc.Service {
  $core.String get $name => 'goshield.prekey.PreKeyService';

  PreKeyServiceBase() {
    $addMethod(
        $grpc.ServiceMethod<$0.UploadPreKeysRequest, $0.UploadPreKeysResponse>(
            'UploadPreKeys',
            uploadPreKeys_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.UploadPreKeysRequest.fromBuffer(value),
            ($0.UploadPreKeysResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.FetchPreKeyBundleRequest, $0.PreKeyBundle>(
            'FetchPreKeyBundle',
            fetchPreKeyBundle_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.FetchPreKeyBundleRequest.fromBuffer(value),
            ($0.PreKeyBundle value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ReplenishPreKeysRequest,
            $0.ReplenishPreKeysResponse>(
        'ReplenishPreKeys',
        replenishPreKeys_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ReplenishPreKeysRequest.fromBuffer(value),
        ($0.ReplenishPreKeysResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetPreKeyCountRequest,
            $0.GetPreKeyCountResponse>(
        'GetPreKeyCount',
        getPreKeyCount_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetPreKeyCountRequest.fromBuffer(value),
        ($0.GetPreKeyCountResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.UploadPreKeysResponse> uploadPreKeys_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.UploadPreKeysRequest> $request) async {
    return uploadPreKeys($call, await $request);
  }

  $async.Future<$0.UploadPreKeysResponse> uploadPreKeys(
      $grpc.ServiceCall call, $0.UploadPreKeysRequest request);

  $async.Future<$0.PreKeyBundle> fetchPreKeyBundle_Pre($grpc.ServiceCall $call,
      $async.Future<$0.FetchPreKeyBundleRequest> $request) async {
    return fetchPreKeyBundle($call, await $request);
  }

  $async.Future<$0.PreKeyBundle> fetchPreKeyBundle(
      $grpc.ServiceCall call, $0.FetchPreKeyBundleRequest request);

  $async.Future<$0.ReplenishPreKeysResponse> replenishPreKeys_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ReplenishPreKeysRequest> $request) async {
    return replenishPreKeys($call, await $request);
  }

  $async.Future<$0.ReplenishPreKeysResponse> replenishPreKeys(
      $grpc.ServiceCall call, $0.ReplenishPreKeysRequest request);

  $async.Future<$0.GetPreKeyCountResponse> getPreKeyCount_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetPreKeyCountRequest> $request) async {
    return getPreKeyCount($call, await $request);
  }

  $async.Future<$0.GetPreKeyCountResponse> getPreKeyCount(
      $grpc.ServiceCall call, $0.GetPreKeyCountRequest request);
}
