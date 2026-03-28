// This is a generated file - do not edit.
//
// Generated from prekey.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use uploadPreKeysRequestDescriptor instead')
const UploadPreKeysRequest$json = {
  '1': 'UploadPreKeysRequest',
  '2': [
    {'1': 'identity_key', '3': 1, '4': 1, '5': 12, '10': 'identityKey'},
    {
      '1': 'signed_prekey',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goshield.prekey.SignedPreKey',
      '10': 'signedPrekey'
    },
    {
      '1': 'one_time_prekeys',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.goshield.prekey.OneTimePreKey',
      '10': 'oneTimePrekeys'
    },
  ],
};

/// Descriptor for `UploadPreKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uploadPreKeysRequestDescriptor = $convert.base64Decode(
    'ChRVcGxvYWRQcmVLZXlzUmVxdWVzdBIhCgxpZGVudGl0eV9rZXkYASABKAxSC2lkZW50aXR5S2'
    'V5EkIKDXNpZ25lZF9wcmVrZXkYAiABKAsyHS5nb3NoaWVsZC5wcmVrZXkuU2lnbmVkUHJlS2V5'
    'UgxzaWduZWRQcmVrZXkSSAoQb25lX3RpbWVfcHJla2V5cxgDIAMoCzIeLmdvc2hpZWxkLnByZW'
    'tleS5PbmVUaW1lUHJlS2V5Ug5vbmVUaW1lUHJla2V5cw==');

@$core.Deprecated('Use signedPreKeyDescriptor instead')
const SignedPreKey$json = {
  '1': 'SignedPreKey',
  '2': [
    {'1': 'key_id', '3': 1, '4': 1, '5': 13, '10': 'keyId'},
    {'1': 'public_key', '3': 2, '4': 1, '5': 12, '10': 'publicKey'},
    {'1': 'signature', '3': 3, '4': 1, '5': 12, '10': 'signature'},
  ],
};

/// Descriptor for `SignedPreKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signedPreKeyDescriptor = $convert.base64Decode(
    'CgxTaWduZWRQcmVLZXkSFQoGa2V5X2lkGAEgASgNUgVrZXlJZBIdCgpwdWJsaWNfa2V5GAIgAS'
    'gMUglwdWJsaWNLZXkSHAoJc2lnbmF0dXJlGAMgASgMUglzaWduYXR1cmU=');

@$core.Deprecated('Use oneTimePreKeyDescriptor instead')
const OneTimePreKey$json = {
  '1': 'OneTimePreKey',
  '2': [
    {'1': 'key_id', '3': 1, '4': 1, '5': 13, '10': 'keyId'},
    {'1': 'public_key', '3': 2, '4': 1, '5': 12, '10': 'publicKey'},
  ],
};

/// Descriptor for `OneTimePreKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List oneTimePreKeyDescriptor = $convert.base64Decode(
    'Cg1PbmVUaW1lUHJlS2V5EhUKBmtleV9pZBgBIAEoDVIFa2V5SWQSHQoKcHVibGljX2tleRgCIA'
    'EoDFIJcHVibGljS2V5');

@$core.Deprecated('Use preKeyBundleDescriptor instead')
const PreKeyBundle$json = {
  '1': 'PreKeyBundle',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'identity_key', '3': 2, '4': 1, '5': 12, '10': 'identityKey'},
    {
      '1': 'signed_prekey',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.goshield.prekey.SignedPreKey',
      '10': 'signedPrekey'
    },
    {
      '1': 'one_time_prekey',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.goshield.prekey.OneTimePreKey',
      '10': 'oneTimePrekey'
    },
  ],
};

/// Descriptor for `PreKeyBundle`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List preKeyBundleDescriptor = $convert.base64Decode(
    'CgxQcmVLZXlCdW5kbGUSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEiEKDGlkZW50aXR5X2tleR'
    'gCIAEoDFILaWRlbnRpdHlLZXkSQgoNc2lnbmVkX3ByZWtleRgDIAEoCzIdLmdvc2hpZWxkLnBy'
    'ZWtleS5TaWduZWRQcmVLZXlSDHNpZ25lZFByZWtleRJGCg9vbmVfdGltZV9wcmVrZXkYBCABKA'
    'syHi5nb3NoaWVsZC5wcmVrZXkuT25lVGltZVByZUtleVINb25lVGltZVByZWtleQ==');

@$core.Deprecated('Use fetchPreKeyBundleRequestDescriptor instead')
const FetchPreKeyBundleRequest$json = {
  '1': 'FetchPreKeyBundleRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `FetchPreKeyBundleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchPreKeyBundleRequestDescriptor =
    $convert.base64Decode(
        'ChhGZXRjaFByZUtleUJ1bmRsZVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use uploadPreKeysResponseDescriptor instead')
const UploadPreKeysResponse$json = {
  '1': 'UploadPreKeysResponse',
};

/// Descriptor for `UploadPreKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uploadPreKeysResponseDescriptor =
    $convert.base64Decode('ChVVcGxvYWRQcmVLZXlzUmVzcG9uc2U=');

@$core.Deprecated('Use replenishPreKeysRequestDescriptor instead')
const ReplenishPreKeysRequest$json = {
  '1': 'ReplenishPreKeysRequest',
  '2': [
    {
      '1': 'one_time_prekeys',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goshield.prekey.OneTimePreKey',
      '10': 'oneTimePrekeys'
    },
  ],
};

/// Descriptor for `ReplenishPreKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replenishPreKeysRequestDescriptor =
    $convert.base64Decode(
        'ChdSZXBsZW5pc2hQcmVLZXlzUmVxdWVzdBJIChBvbmVfdGltZV9wcmVrZXlzGAEgAygLMh4uZ2'
        '9zaGllbGQucHJla2V5Lk9uZVRpbWVQcmVLZXlSDm9uZVRpbWVQcmVrZXlz');

@$core.Deprecated('Use replenishPreKeysResponseDescriptor instead')
const ReplenishPreKeysResponse$json = {
  '1': 'ReplenishPreKeysResponse',
};

/// Descriptor for `ReplenishPreKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List replenishPreKeysResponseDescriptor =
    $convert.base64Decode('ChhSZXBsZW5pc2hQcmVLZXlzUmVzcG9uc2U=');

@$core.Deprecated('Use getPreKeyCountRequestDescriptor instead')
const GetPreKeyCountRequest$json = {
  '1': 'GetPreKeyCountRequest',
};

/// Descriptor for `GetPreKeyCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPreKeyCountRequestDescriptor =
    $convert.base64Decode('ChVHZXRQcmVLZXlDb3VudFJlcXVlc3Q=');

@$core.Deprecated('Use getPreKeyCountResponseDescriptor instead')
const GetPreKeyCountResponse$json = {
  '1': 'GetPreKeyCountResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `GetPreKeyCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPreKeyCountResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRQcmVLZXlDb3VudFJlc3BvbnNlEhQKBWNvdW50GAEgASgFUgVjb3VudA==');
