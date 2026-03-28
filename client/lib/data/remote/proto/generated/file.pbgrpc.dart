// This is a generated file - do not edit.
//
// Generated from file.proto.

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

import 'file.pb.dart' as $0;

export 'file.pb.dart';

@$pb.GrpcServiceName('goshield.file.FileService')
class FileServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  FileServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.RequestUploadResponse> requestUpload(
    $0.RequestUploadRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$requestUpload, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConfirmUploadResponse> confirmUpload(
    $0.ConfirmUploadRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$confirmUpload, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetDownloadURLResponse> getDownloadURL(
    $0.GetDownloadURLRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDownloadURL, request, options: options);
  }

  // method descriptors

  static final _$requestUpload =
      $grpc.ClientMethod<$0.RequestUploadRequest, $0.RequestUploadResponse>(
          '/goshield.file.FileService/RequestUpload',
          ($0.RequestUploadRequest value) => value.writeToBuffer(),
          $0.RequestUploadResponse.fromBuffer);
  static final _$confirmUpload =
      $grpc.ClientMethod<$0.ConfirmUploadRequest, $0.ConfirmUploadResponse>(
          '/goshield.file.FileService/ConfirmUpload',
          ($0.ConfirmUploadRequest value) => value.writeToBuffer(),
          $0.ConfirmUploadResponse.fromBuffer);
  static final _$getDownloadURL =
      $grpc.ClientMethod<$0.GetDownloadURLRequest, $0.GetDownloadURLResponse>(
          '/goshield.file.FileService/GetDownloadURL',
          ($0.GetDownloadURLRequest value) => value.writeToBuffer(),
          $0.GetDownloadURLResponse.fromBuffer);
}

@$pb.GrpcServiceName('goshield.file.FileService')
abstract class FileServiceBase extends $grpc.Service {
  $core.String get $name => 'goshield.file.FileService';

  FileServiceBase() {
    $addMethod(
        $grpc.ServiceMethod<$0.RequestUploadRequest, $0.RequestUploadResponse>(
            'RequestUpload',
            requestUpload_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RequestUploadRequest.fromBuffer(value),
            ($0.RequestUploadResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ConfirmUploadRequest, $0.ConfirmUploadResponse>(
            'ConfirmUpload',
            confirmUpload_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ConfirmUploadRequest.fromBuffer(value),
            ($0.ConfirmUploadResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetDownloadURLRequest,
            $0.GetDownloadURLResponse>(
        'GetDownloadURL',
        getDownloadURL_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetDownloadURLRequest.fromBuffer(value),
        ($0.GetDownloadURLResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.RequestUploadResponse> requestUpload_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RequestUploadRequest> $request) async {
    return requestUpload($call, await $request);
  }

  $async.Future<$0.RequestUploadResponse> requestUpload(
      $grpc.ServiceCall call, $0.RequestUploadRequest request);

  $async.Future<$0.ConfirmUploadResponse> confirmUpload_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ConfirmUploadRequest> $request) async {
    return confirmUpload($call, await $request);
  }

  $async.Future<$0.ConfirmUploadResponse> confirmUpload(
      $grpc.ServiceCall call, $0.ConfirmUploadRequest request);

  $async.Future<$0.GetDownloadURLResponse> getDownloadURL_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetDownloadURLRequest> $request) async {
    return getDownloadURL($call, await $request);
  }

  $async.Future<$0.GetDownloadURLResponse> getDownloadURL(
      $grpc.ServiceCall call, $0.GetDownloadURLRequest request);
}
