// This is a generated file - do not edit.
//
// Generated from auth.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class RegisterRequest extends $pb.GeneratedMessage {
  factory RegisterRequest({
    $core.String? username,
    $core.List<$core.int>? srpSalt,
    $core.List<$core.int>? srpVerifier,
    $core.String? displayName,
  }) {
    final result = create();
    if (username != null) result.username = username;
    if (srpSalt != null) result.srpSalt = srpSalt;
    if (srpVerifier != null) result.srpVerifier = srpVerifier;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  RegisterRequest._();

  factory RegisterRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RegisterRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'srpSalt', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'srpVerifier', $pb.PbFieldType.OY)
    ..aOS(4, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterRequest copyWith(void Function(RegisterRequest) updates) =>
      super.copyWith((message) => updates(message as RegisterRequest))
          as RegisterRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RegisterRequest create() => RegisterRequest._();
  @$core.override
  RegisterRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RegisterRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterRequest>(create);
  static RegisterRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get srpSalt => $_getN(1);
  @$pb.TagNumber(2)
  set srpSalt($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSrpSalt() => $_has(1);
  @$pb.TagNumber(2)
  void clearSrpSalt() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get srpVerifier => $_getN(2);
  @$pb.TagNumber(3)
  set srpVerifier($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSrpVerifier() => $_has(2);
  @$pb.TagNumber(3)
  void clearSrpVerifier() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get displayName => $_getSZ(3);
  @$pb.TagNumber(4)
  set displayName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDisplayName() => $_has(3);
  @$pb.TagNumber(4)
  void clearDisplayName() => $_clearField(4);
}

class RegisterResponse extends $pb.GeneratedMessage {
  factory RegisterResponse({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  RegisterResponse._();

  factory RegisterResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RegisterResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterResponse copyWith(void Function(RegisterResponse) updates) =>
      super.copyWith((message) => updates(message as RegisterResponse))
          as RegisterResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RegisterResponse create() => RegisterResponse._();
  @$core.override
  RegisterResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RegisterResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterResponse>(create);
  static RegisterResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class LoginStep1Request extends $pb.GeneratedMessage {
  factory LoginStep1Request({
    $core.String? username,
  }) {
    final result = create();
    if (username != null) result.username = username;
    return result;
  }

  LoginStep1Request._();

  factory LoginStep1Request.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoginStep1Request.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginStep1Request',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep1Request clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep1Request copyWith(void Function(LoginStep1Request) updates) =>
      super.copyWith((message) => updates(message as LoginStep1Request))
          as LoginStep1Request;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoginStep1Request create() => LoginStep1Request._();
  @$core.override
  LoginStep1Request createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoginStep1Request getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginStep1Request>(create);
  static LoginStep1Request? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class LoginStep1Response extends $pb.GeneratedMessage {
  factory LoginStep1Response({
    $core.List<$core.int>? srpSalt,
    $core.List<$core.int>? serverEphemeral,
  }) {
    final result = create();
    if (srpSalt != null) result.srpSalt = srpSalt;
    if (serverEphemeral != null) result.serverEphemeral = serverEphemeral;
    return result;
  }

  LoginStep1Response._();

  factory LoginStep1Response.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoginStep1Response.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginStep1Response',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'srpSalt', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'serverEphemeral', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep1Response clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep1Response copyWith(void Function(LoginStep1Response) updates) =>
      super.copyWith((message) => updates(message as LoginStep1Response))
          as LoginStep1Response;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoginStep1Response create() => LoginStep1Response._();
  @$core.override
  LoginStep1Response createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoginStep1Response getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginStep1Response>(create);
  static LoginStep1Response? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get srpSalt => $_getN(0);
  @$pb.TagNumber(1)
  set srpSalt($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSrpSalt() => $_has(0);
  @$pb.TagNumber(1)
  void clearSrpSalt() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get serverEphemeral => $_getN(1);
  @$pb.TagNumber(2)
  set serverEphemeral($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServerEphemeral() => $_has(1);
  @$pb.TagNumber(2)
  void clearServerEphemeral() => $_clearField(2);
}

class LoginStep2Request extends $pb.GeneratedMessage {
  factory LoginStep2Request({
    $core.String? username,
    $core.List<$core.int>? clientEphemeral,
    $core.List<$core.int>? clientProof,
  }) {
    final result = create();
    if (username != null) result.username = username;
    if (clientEphemeral != null) result.clientEphemeral = clientEphemeral;
    if (clientProof != null) result.clientProof = clientProof;
    return result;
  }

  LoginStep2Request._();

  factory LoginStep2Request.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoginStep2Request.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginStep2Request',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'clientEphemeral', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'clientProof', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep2Request clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep2Request copyWith(void Function(LoginStep2Request) updates) =>
      super.copyWith((message) => updates(message as LoginStep2Request))
          as LoginStep2Request;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoginStep2Request create() => LoginStep2Request._();
  @$core.override
  LoginStep2Request createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoginStep2Request getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginStep2Request>(create);
  static LoginStep2Request? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get clientEphemeral => $_getN(1);
  @$pb.TagNumber(2)
  set clientEphemeral($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClientEphemeral() => $_has(1);
  @$pb.TagNumber(2)
  void clearClientEphemeral() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get clientProof => $_getN(2);
  @$pb.TagNumber(3)
  set clientProof($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClientProof() => $_has(2);
  @$pb.TagNumber(3)
  void clearClientProof() => $_clearField(3);
}

class LoginStep2Response extends $pb.GeneratedMessage {
  factory LoginStep2Response({
    $core.List<$core.int>? serverProof,
    $core.String? sessionToken,
    $core.bool? requires2fa,
  }) {
    final result = create();
    if (serverProof != null) result.serverProof = serverProof;
    if (sessionToken != null) result.sessionToken = sessionToken;
    if (requires2fa != null) result.requires2fa = requires2fa;
    return result;
  }

  LoginStep2Response._();

  factory LoginStep2Response.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoginStep2Response.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginStep2Response',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'serverProof', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'sessionToken')
    ..aOB(3, _omitFieldNames ? '' : 'requires2fa', protoName: 'requires_2fa')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep2Response clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginStep2Response copyWith(void Function(LoginStep2Response) updates) =>
      super.copyWith((message) => updates(message as LoginStep2Response))
          as LoginStep2Response;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoginStep2Response create() => LoginStep2Response._();
  @$core.override
  LoginStep2Response createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoginStep2Response getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginStep2Response>(create);
  static LoginStep2Response? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get serverProof => $_getN(0);
  @$pb.TagNumber(1)
  set serverProof($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasServerProof() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerProof() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sessionToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get requires2fa => $_getBF(2);
  @$pb.TagNumber(3)
  set requires2fa($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRequires2fa() => $_has(2);
  @$pb.TagNumber(3)
  void clearRequires2fa() => $_clearField(3);
}

class Verify2FARequest extends $pb.GeneratedMessage {
  factory Verify2FARequest({
    $core.String? sessionToken,
    $core.String? totpCode,
  }) {
    final result = create();
    if (sessionToken != null) result.sessionToken = sessionToken;
    if (totpCode != null) result.totpCode = totpCode;
    return result;
  }

  Verify2FARequest._();

  factory Verify2FARequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Verify2FARequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Verify2FARequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionToken')
    ..aOS(2, _omitFieldNames ? '' : 'totpCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Verify2FARequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Verify2FARequest copyWith(void Function(Verify2FARequest) updates) =>
      super.copyWith((message) => updates(message as Verify2FARequest))
          as Verify2FARequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Verify2FARequest create() => Verify2FARequest._();
  @$core.override
  Verify2FARequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Verify2FARequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Verify2FARequest>(create);
  static Verify2FARequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get totpCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set totpCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotpCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotpCode() => $_clearField(2);
}

class Setup2FARequest extends $pb.GeneratedMessage {
  factory Setup2FARequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  Setup2FARequest._();

  factory Setup2FARequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Setup2FARequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Setup2FARequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Setup2FARequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Setup2FARequest copyWith(void Function(Setup2FARequest) updates) =>
      super.copyWith((message) => updates(message as Setup2FARequest))
          as Setup2FARequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Setup2FARequest create() => Setup2FARequest._();
  @$core.override
  Setup2FARequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Setup2FARequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Setup2FARequest>(create);
  static Setup2FARequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class Setup2FAResponse extends $pb.GeneratedMessage {
  factory Setup2FAResponse({
    $core.String? totpSecret,
    $core.String? qrUri,
  }) {
    final result = create();
    if (totpSecret != null) result.totpSecret = totpSecret;
    if (qrUri != null) result.qrUri = qrUri;
    return result;
  }

  Setup2FAResponse._();

  factory Setup2FAResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Setup2FAResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Setup2FAResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'totpSecret')
    ..aOS(2, _omitFieldNames ? '' : 'qrUri')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Setup2FAResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Setup2FAResponse copyWith(void Function(Setup2FAResponse) updates) =>
      super.copyWith((message) => updates(message as Setup2FAResponse))
          as Setup2FAResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Setup2FAResponse create() => Setup2FAResponse._();
  @$core.override
  Setup2FAResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Setup2FAResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Setup2FAResponse>(create);
  static Setup2FAResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get totpSecret => $_getSZ(0);
  @$pb.TagNumber(1)
  set totpSecret($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTotpSecret() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotpSecret() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get qrUri => $_getSZ(1);
  @$pb.TagNumber(2)
  set qrUri($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQrUri() => $_has(1);
  @$pb.TagNumber(2)
  void clearQrUri() => $_clearField(2);
}

class RefreshTokenRequest extends $pb.GeneratedMessage {
  factory RefreshTokenRequest({
    $core.String? refreshToken,
  }) {
    final result = create();
    if (refreshToken != null) result.refreshToken = refreshToken;
    return result;
  }

  RefreshTokenRequest._();

  factory RefreshTokenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RefreshTokenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshTokenRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'refreshToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshTokenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshTokenRequest copyWith(void Function(RefreshTokenRequest) updates) =>
      super.copyWith((message) => updates(message as RefreshTokenRequest))
          as RefreshTokenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RefreshTokenRequest create() => RefreshTokenRequest._();
  @$core.override
  RefreshTokenRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RefreshTokenRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshTokenRequest>(create);
  static RefreshTokenRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get refreshToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set refreshToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRefreshToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearRefreshToken() => $_clearField(1);
}

class TokenResponse extends $pb.GeneratedMessage {
  factory TokenResponse({
    $core.String? accessToken,
    $core.String? refreshToken,
    $fixnum.Int64? expiresAt,
  }) {
    final result = create();
    if (accessToken != null) result.accessToken = accessToken;
    if (refreshToken != null) result.refreshToken = refreshToken;
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  TokenResponse._();

  factory TokenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TokenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TokenResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goshield.auth'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'accessToken')
    ..aOS(2, _omitFieldNames ? '' : 'refreshToken')
    ..aInt64(3, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TokenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TokenResponse copyWith(void Function(TokenResponse) updates) =>
      super.copyWith((message) => updates(message as TokenResponse))
          as TokenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TokenResponse create() => TokenResponse._();
  @$core.override
  TokenResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TokenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TokenResponse>(create);
  static TokenResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get accessToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set accessToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAccessToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccessToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get refreshToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set refreshToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRefreshToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearRefreshToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get expiresAt => $_getI64(2);
  @$pb.TagNumber(3)
  set expiresAt($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExpiresAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpiresAt() => $_clearField(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
