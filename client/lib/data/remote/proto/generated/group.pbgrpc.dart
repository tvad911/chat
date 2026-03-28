// This is a generated file - do not edit.
//
// Generated from group.proto.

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

import 'group.pb.dart' as $0;

export 'group.pb.dart';

@$pb.GrpcServiceName('goshield.group.GroupService')
class GroupServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  GroupServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.GroupInfo> createGroup(
    $0.CreateGroupRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createGroup, request, options: options);
  }

  $grpc.ResponseFuture<$0.GroupInfo> getGroup(
    $0.GetGroupRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getGroup, request, options: options);
  }

  $grpc.ResponseFuture<$0.AddMemberResponse> addMember(
    $0.AddMemberRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$addMember, request, options: options);
  }

  $grpc.ResponseFuture<$0.RemoveMemberResponse> removeMember(
    $0.RemoveMemberRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$removeMember, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetMembersResponse> getMembers(
    $0.GetMembersRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMembers, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetUserGroupsResponse> getUserGroups(
    $0.GetUserGroupsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getUserGroups, request, options: options);
  }

  // method descriptors

  static final _$createGroup =
      $grpc.ClientMethod<$0.CreateGroupRequest, $0.GroupInfo>(
          '/goshield.group.GroupService/CreateGroup',
          ($0.CreateGroupRequest value) => value.writeToBuffer(),
          $0.GroupInfo.fromBuffer);
  static final _$getGroup =
      $grpc.ClientMethod<$0.GetGroupRequest, $0.GroupInfo>(
          '/goshield.group.GroupService/GetGroup',
          ($0.GetGroupRequest value) => value.writeToBuffer(),
          $0.GroupInfo.fromBuffer);
  static final _$addMember =
      $grpc.ClientMethod<$0.AddMemberRequest, $0.AddMemberResponse>(
          '/goshield.group.GroupService/AddMember',
          ($0.AddMemberRequest value) => value.writeToBuffer(),
          $0.AddMemberResponse.fromBuffer);
  static final _$removeMember =
      $grpc.ClientMethod<$0.RemoveMemberRequest, $0.RemoveMemberResponse>(
          '/goshield.group.GroupService/RemoveMember',
          ($0.RemoveMemberRequest value) => value.writeToBuffer(),
          $0.RemoveMemberResponse.fromBuffer);
  static final _$getMembers =
      $grpc.ClientMethod<$0.GetMembersRequest, $0.GetMembersResponse>(
          '/goshield.group.GroupService/GetMembers',
          ($0.GetMembersRequest value) => value.writeToBuffer(),
          $0.GetMembersResponse.fromBuffer);
  static final _$getUserGroups =
      $grpc.ClientMethod<$0.GetUserGroupsRequest, $0.GetUserGroupsResponse>(
          '/goshield.group.GroupService/GetUserGroups',
          ($0.GetUserGroupsRequest value) => value.writeToBuffer(),
          $0.GetUserGroupsResponse.fromBuffer);
}

@$pb.GrpcServiceName('goshield.group.GroupService')
abstract class GroupServiceBase extends $grpc.Service {
  $core.String get $name => 'goshield.group.GroupService';

  GroupServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.CreateGroupRequest, $0.GroupInfo>(
        'CreateGroup',
        createGroup_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreateGroupRequest.fromBuffer(value),
        ($0.GroupInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetGroupRequest, $0.GroupInfo>(
        'GetGroup',
        getGroup_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetGroupRequest.fromBuffer(value),
        ($0.GroupInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.AddMemberRequest, $0.AddMemberResponse>(
        'AddMember',
        addMember_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.AddMemberRequest.fromBuffer(value),
        ($0.AddMemberResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.RemoveMemberRequest, $0.RemoveMemberResponse>(
            'RemoveMember',
            removeMember_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RemoveMemberRequest.fromBuffer(value),
            ($0.RemoveMemberResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetMembersRequest, $0.GetMembersResponse>(
        'GetMembers',
        getMembers_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetMembersRequest.fromBuffer(value),
        ($0.GetMembersResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetUserGroupsRequest, $0.GetUserGroupsResponse>(
            'GetUserGroups',
            getUserGroups_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetUserGroupsRequest.fromBuffer(value),
            ($0.GetUserGroupsResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.GroupInfo> createGroup_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CreateGroupRequest> $request) async {
    return createGroup($call, await $request);
  }

  $async.Future<$0.GroupInfo> createGroup(
      $grpc.ServiceCall call, $0.CreateGroupRequest request);

  $async.Future<$0.GroupInfo> getGroup_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetGroupRequest> $request) async {
    return getGroup($call, await $request);
  }

  $async.Future<$0.GroupInfo> getGroup(
      $grpc.ServiceCall call, $0.GetGroupRequest request);

  $async.Future<$0.AddMemberResponse> addMember_Pre($grpc.ServiceCall $call,
      $async.Future<$0.AddMemberRequest> $request) async {
    return addMember($call, await $request);
  }

  $async.Future<$0.AddMemberResponse> addMember(
      $grpc.ServiceCall call, $0.AddMemberRequest request);

  $async.Future<$0.RemoveMemberResponse> removeMember_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RemoveMemberRequest> $request) async {
    return removeMember($call, await $request);
  }

  $async.Future<$0.RemoveMemberResponse> removeMember(
      $grpc.ServiceCall call, $0.RemoveMemberRequest request);

  $async.Future<$0.GetMembersResponse> getMembers_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetMembersRequest> $request) async {
    return getMembers($call, await $request);
  }

  $async.Future<$0.GetMembersResponse> getMembers(
      $grpc.ServiceCall call, $0.GetMembersRequest request);

  $async.Future<$0.GetUserGroupsResponse> getUserGroups_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetUserGroupsRequest> $request) async {
    return getUserGroups($call, await $request);
  }

  $async.Future<$0.GetUserGroupsResponse> getUserGroups(
      $grpc.ServiceCall call, $0.GetUserGroupsRequest request);
}
