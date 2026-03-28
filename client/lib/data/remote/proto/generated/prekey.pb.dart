// This is a generated file - do not edit.
//
// Generated from prekey.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class UploadPreKeysRequest extends $pb.GeneratedMessage {
  factory UploadPreKeysRequest({
    $core.List<$core.int>? identityKey,
    SignedPreKey? signedPrekey,
    $core.Iterable<OneTimePreKey>? oneTimePrekeys,
  }) {
    final result = create();
    if (identityKey != null) result.identityKey = identityKey;
    if (signedPrekey != null) result.signedPrekey = signedPrekey;
    if (oneTimePrekeys != null) result.oneTimePrekeys.addAll(oneTimePrekeys);
    return result;
  }

  UploadPreKeysRequest._();

  factory UploadPreKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UploadPreKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UploadPreKeysRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'identityKey', $pb.PbFieldType.OY)
    ..aOM<SignedPreKey>(2, _omitFieldNames ? '' : 'signedPrekey',
        subBuilder: SignedPreKey.create)
    ..pPM<OneTimePreKey>(3, _omitFieldNames ? '' : 'oneTimePrekeys',
        subBuilder: OneTimePreKey.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadPreKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadPreKeysRequest copyWith(void Function(UploadPreKeysRequest) updates) =>
      super.copyWith((message) => updates(message as UploadPreKeysRequest))
          as UploadPreKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UploadPreKeysRequest create() => UploadPreKeysRequest._();
  @$core.override
  UploadPreKeysRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UploadPreKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UploadPreKeysRequest>(create);
  static UploadPreKeysRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get identityKey => $_getN(0);
  @$pb.TagNumber(1)
  set identityKey($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdentityKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdentityKey() => $_clearField(1);

  @$pb.TagNumber(2)
  SignedPreKey get signedPrekey => $_getN(1);
  @$pb.TagNumber(2)
  set signedPrekey(SignedPreKey value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSignedPrekey() => $_has(1);
  @$pb.TagNumber(2)
  void clearSignedPrekey() => $_clearField(2);
  @$pb.TagNumber(2)
  SignedPreKey ensureSignedPrekey() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<OneTimePreKey> get oneTimePrekeys => $_getList(2);
}

class SignedPreKey extends $pb.GeneratedMessage {
  factory SignedPreKey({
    $core.int? keyId,
    $core.List<$core.int>? publicKey,
    $core.List<$core.int>? signature,
  }) {
    final result = create();
    if (keyId != null) result.keyId = keyId;
    if (publicKey != null) result.publicKey = publicKey;
    if (signature != null) result.signature = signature;
    return result;
  }

  SignedPreKey._();

  factory SignedPreKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SignedPreKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignedPreKey',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'keyId', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'signature', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignedPreKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignedPreKey copyWith(void Function(SignedPreKey) updates) =>
      super.copyWith((message) => updates(message as SignedPreKey))
          as SignedPreKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SignedPreKey create() => SignedPreKey._();
  @$core.override
  SignedPreKey createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SignedPreKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignedPreKey>(create);
  static SignedPreKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get keyId => $_getIZ(0);
  @$pb.TagNumber(1)
  set keyId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKeyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearKeyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get publicKey => $_getN(1);
  @$pb.TagNumber(2)
  set publicKey($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPublicKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearPublicKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get signature => $_getN(2);
  @$pb.TagNumber(3)
  set signature($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSignature() => $_has(2);
  @$pb.TagNumber(3)
  void clearSignature() => $_clearField(3);
}

class OneTimePreKey extends $pb.GeneratedMessage {
  factory OneTimePreKey({
    $core.int? keyId,
    $core.List<$core.int>? publicKey,
  }) {
    final result = create();
    if (keyId != null) result.keyId = keyId;
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  OneTimePreKey._();

  factory OneTimePreKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OneTimePreKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OneTimePreKey',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'keyId', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OneTimePreKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OneTimePreKey copyWith(void Function(OneTimePreKey) updates) =>
      super.copyWith((message) => updates(message as OneTimePreKey))
          as OneTimePreKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OneTimePreKey create() => OneTimePreKey._();
  @$core.override
  OneTimePreKey createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static OneTimePreKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OneTimePreKey>(create);
  static OneTimePreKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get keyId => $_getIZ(0);
  @$pb.TagNumber(1)
  set keyId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKeyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearKeyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get publicKey => $_getN(1);
  @$pb.TagNumber(2)
  set publicKey($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPublicKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearPublicKey() => $_clearField(2);
}

class PreKeyBundle extends $pb.GeneratedMessage {
  factory PreKeyBundle({
    $core.String? userId,
    $core.List<$core.int>? identityKey,
    SignedPreKey? signedPrekey,
    OneTimePreKey? oneTimePrekey,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    if (identityKey != null) result.identityKey = identityKey;
    if (signedPrekey != null) result.signedPrekey = signedPrekey;
    if (oneTimePrekey != null) result.oneTimePrekey = oneTimePrekey;
    return result;
  }

  PreKeyBundle._();

  factory PreKeyBundle.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PreKeyBundle.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreKeyBundle',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'identityKey', $pb.PbFieldType.OY)
    ..aOM<SignedPreKey>(3, _omitFieldNames ? '' : 'signedPrekey',
        subBuilder: SignedPreKey.create)
    ..aOM<OneTimePreKey>(4, _omitFieldNames ? '' : 'oneTimePrekey',
        subBuilder: OneTimePreKey.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreKeyBundle clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreKeyBundle copyWith(void Function(PreKeyBundle) updates) =>
      super.copyWith((message) => updates(message as PreKeyBundle))
          as PreKeyBundle;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PreKeyBundle create() => PreKeyBundle._();
  @$core.override
  PreKeyBundle createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PreKeyBundle getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PreKeyBundle>(create);
  static PreKeyBundle? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get identityKey => $_getN(1);
  @$pb.TagNumber(2)
  set identityKey($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIdentityKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearIdentityKey() => $_clearField(2);

  @$pb.TagNumber(3)
  SignedPreKey get signedPrekey => $_getN(2);
  @$pb.TagNumber(3)
  set signedPrekey(SignedPreKey value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSignedPrekey() => $_has(2);
  @$pb.TagNumber(3)
  void clearSignedPrekey() => $_clearField(3);
  @$pb.TagNumber(3)
  SignedPreKey ensureSignedPrekey() => $_ensure(2);

  @$pb.TagNumber(4)
  OneTimePreKey get oneTimePrekey => $_getN(3);
  @$pb.TagNumber(4)
  set oneTimePrekey(OneTimePreKey value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasOneTimePrekey() => $_has(3);
  @$pb.TagNumber(4)
  void clearOneTimePrekey() => $_clearField(4);
  @$pb.TagNumber(4)
  OneTimePreKey ensureOneTimePrekey() => $_ensure(3);
}

class FetchPreKeyBundleRequest extends $pb.GeneratedMessage {
  factory FetchPreKeyBundleRequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  FetchPreKeyBundleRequest._();

  factory FetchPreKeyBundleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FetchPreKeyBundleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchPreKeyBundleRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchPreKeyBundleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchPreKeyBundleRequest copyWith(
          void Function(FetchPreKeyBundleRequest) updates) =>
      super.copyWith((message) => updates(message as FetchPreKeyBundleRequest))
          as FetchPreKeyBundleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FetchPreKeyBundleRequest create() => FetchPreKeyBundleRequest._();
  @$core.override
  FetchPreKeyBundleRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FetchPreKeyBundleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchPreKeyBundleRequest>(create);
  static FetchPreKeyBundleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class UploadPreKeysResponse extends $pb.GeneratedMessage {
  factory UploadPreKeysResponse() => create();

  UploadPreKeysResponse._();

  factory UploadPreKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UploadPreKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UploadPreKeysResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadPreKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UploadPreKeysResponse copyWith(
          void Function(UploadPreKeysResponse) updates) =>
      super.copyWith((message) => updates(message as UploadPreKeysResponse))
          as UploadPreKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UploadPreKeysResponse create() => UploadPreKeysResponse._();
  @$core.override
  UploadPreKeysResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UploadPreKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UploadPreKeysResponse>(create);
  static UploadPreKeysResponse? _defaultInstance;
}

class ReplenishPreKeysRequest extends $pb.GeneratedMessage {
  factory ReplenishPreKeysRequest({
    $core.Iterable<OneTimePreKey>? oneTimePrekeys,
  }) {
    final result = create();
    if (oneTimePrekeys != null) result.oneTimePrekeys.addAll(oneTimePrekeys);
    return result;
  }

  ReplenishPreKeysRequest._();

  factory ReplenishPreKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ReplenishPreKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReplenishPreKeysRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..pPM<OneTimePreKey>(1, _omitFieldNames ? '' : 'oneTimePrekeys',
        subBuilder: OneTimePreKey.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplenishPreKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplenishPreKeysRequest copyWith(
          void Function(ReplenishPreKeysRequest) updates) =>
      super.copyWith((message) => updates(message as ReplenishPreKeysRequest))
          as ReplenishPreKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReplenishPreKeysRequest create() => ReplenishPreKeysRequest._();
  @$core.override
  ReplenishPreKeysRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ReplenishPreKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReplenishPreKeysRequest>(create);
  static ReplenishPreKeysRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OneTimePreKey> get oneTimePrekeys => $_getList(0);
}

class ReplenishPreKeysResponse extends $pb.GeneratedMessage {
  factory ReplenishPreKeysResponse() => create();

  ReplenishPreKeysResponse._();

  factory ReplenishPreKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ReplenishPreKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReplenishPreKeysResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplenishPreKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplenishPreKeysResponse copyWith(
          void Function(ReplenishPreKeysResponse) updates) =>
      super.copyWith((message) => updates(message as ReplenishPreKeysResponse))
          as ReplenishPreKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReplenishPreKeysResponse create() => ReplenishPreKeysResponse._();
  @$core.override
  ReplenishPreKeysResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ReplenishPreKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReplenishPreKeysResponse>(create);
  static ReplenishPreKeysResponse? _defaultInstance;
}

class GetPreKeyCountRequest extends $pb.GeneratedMessage {
  factory GetPreKeyCountRequest() => create();

  GetPreKeyCountRequest._();

  factory GetPreKeyCountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPreKeyCountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPreKeyCountRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPreKeyCountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPreKeyCountRequest copyWith(
          void Function(GetPreKeyCountRequest) updates) =>
      super.copyWith((message) => updates(message as GetPreKeyCountRequest))
          as GetPreKeyCountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPreKeyCountRequest create() => GetPreKeyCountRequest._();
  @$core.override
  GetPreKeyCountRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPreKeyCountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPreKeyCountRequest>(create);
  static GetPreKeyCountRequest? _defaultInstance;
}

class GetPreKeyCountResponse extends $pb.GeneratedMessage {
  factory GetPreKeyCountResponse({
    $core.int? count,
  }) {
    final result = create();
    if (count != null) result.count = count;
    return result;
  }

  GetPreKeyCountResponse._();

  factory GetPreKeyCountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPreKeyCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPreKeyCountResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'goshield.prekey'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPreKeyCountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPreKeyCountResponse copyWith(
          void Function(GetPreKeyCountResponse) updates) =>
      super.copyWith((message) => updates(message as GetPreKeyCountResponse))
          as GetPreKeyCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPreKeyCountResponse create() => GetPreKeyCountResponse._();
  @$core.override
  GetPreKeyCountResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPreKeyCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPreKeyCountResponse>(create);
  static GetPreKeyCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
