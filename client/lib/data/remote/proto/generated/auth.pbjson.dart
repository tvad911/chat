// This is a generated file - do not edit.
//
// Generated from auth.proto.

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

@$core.Deprecated('Use registerRequestDescriptor instead')
const RegisterRequest$json = {
  '1': 'RegisterRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'srp_salt', '3': 2, '4': 1, '5': 12, '10': 'srpSalt'},
    {'1': 'srp_verifier', '3': 3, '4': 1, '5': 12, '10': 'srpVerifier'},
    {'1': 'display_name', '3': 4, '4': 1, '5': 9, '10': 'displayName'},
  ],
};

/// Descriptor for `RegisterRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerRequestDescriptor = $convert.base64Decode(
    'Cg9SZWdpc3RlclJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEhkKCHNycF9zYW'
    'x0GAIgASgMUgdzcnBTYWx0EiEKDHNycF92ZXJpZmllchgDIAEoDFILc3JwVmVyaWZpZXISIQoM'
    'ZGlzcGxheV9uYW1lGAQgASgJUgtkaXNwbGF5TmFtZQ==');

@$core.Deprecated('Use registerResponseDescriptor instead')
const RegisterResponse$json = {
  '1': 'RegisterResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `RegisterResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerResponseDescriptor = $convert.base64Decode(
    'ChBSZWdpc3RlclJlc3BvbnNlEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use loginStep1RequestDescriptor instead')
const LoginStep1Request$json = {
  '1': 'LoginStep1Request',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `LoginStep1Request`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginStep1RequestDescriptor = $convert.base64Decode(
    'ChFMb2dpblN0ZXAxUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use loginStep1ResponseDescriptor instead')
const LoginStep1Response$json = {
  '1': 'LoginStep1Response',
  '2': [
    {'1': 'srp_salt', '3': 1, '4': 1, '5': 12, '10': 'srpSalt'},
    {'1': 'server_ephemeral', '3': 2, '4': 1, '5': 12, '10': 'serverEphemeral'},
  ],
};

/// Descriptor for `LoginStep1Response`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginStep1ResponseDescriptor = $convert.base64Decode(
    'ChJMb2dpblN0ZXAxUmVzcG9uc2USGQoIc3JwX3NhbHQYASABKAxSB3NycFNhbHQSKQoQc2Vydm'
    'VyX2VwaGVtZXJhbBgCIAEoDFIPc2VydmVyRXBoZW1lcmFs');

@$core.Deprecated('Use loginStep2RequestDescriptor instead')
const LoginStep2Request$json = {
  '1': 'LoginStep2Request',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'client_ephemeral', '3': 2, '4': 1, '5': 12, '10': 'clientEphemeral'},
    {'1': 'client_proof', '3': 3, '4': 1, '5': 12, '10': 'clientProof'},
  ],
};

/// Descriptor for `LoginStep2Request`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginStep2RequestDescriptor = $convert.base64Decode(
    'ChFMb2dpblN0ZXAyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSKQoQY2xpZW'
    '50X2VwaGVtZXJhbBgCIAEoDFIPY2xpZW50RXBoZW1lcmFsEiEKDGNsaWVudF9wcm9vZhgDIAEo'
    'DFILY2xpZW50UHJvb2Y=');

@$core.Deprecated('Use loginStep2ResponseDescriptor instead')
const LoginStep2Response$json = {
  '1': 'LoginStep2Response',
  '2': [
    {'1': 'server_proof', '3': 1, '4': 1, '5': 12, '10': 'serverProof'},
    {'1': 'session_token', '3': 2, '4': 1, '5': 9, '10': 'sessionToken'},
    {'1': 'requires_2fa', '3': 3, '4': 1, '5': 8, '10': 'requires2fa'},
  ],
};

/// Descriptor for `LoginStep2Response`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginStep2ResponseDescriptor = $convert.base64Decode(
    'ChJMb2dpblN0ZXAyUmVzcG9uc2USIQoMc2VydmVyX3Byb29mGAEgASgMUgtzZXJ2ZXJQcm9vZh'
    'IjCg1zZXNzaW9uX3Rva2VuGAIgASgJUgxzZXNzaW9uVG9rZW4SIQoMcmVxdWlyZXNfMmZhGAMg'
    'ASgIUgtyZXF1aXJlczJmYQ==');

@$core.Deprecated('Use verify2FARequestDescriptor instead')
const Verify2FARequest$json = {
  '1': 'Verify2FARequest',
  '2': [
    {'1': 'session_token', '3': 1, '4': 1, '5': 9, '10': 'sessionToken'},
    {'1': 'totp_code', '3': 2, '4': 1, '5': 9, '10': 'totpCode'},
  ],
};

/// Descriptor for `Verify2FARequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verify2FARequestDescriptor = $convert.base64Decode(
    'ChBWZXJpZnkyRkFSZXF1ZXN0EiMKDXNlc3Npb25fdG9rZW4YASABKAlSDHNlc3Npb25Ub2tlbh'
    'IbCgl0b3RwX2NvZGUYAiABKAlSCHRvdHBDb2Rl');

@$core.Deprecated('Use setup2FARequestDescriptor instead')
const Setup2FARequest$json = {
  '1': 'Setup2FARequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `Setup2FARequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setup2FARequestDescriptor = $convert
    .base64Decode('Cg9TZXR1cDJGQVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use setup2FAResponseDescriptor instead')
const Setup2FAResponse$json = {
  '1': 'Setup2FAResponse',
  '2': [
    {'1': 'totp_secret', '3': 1, '4': 1, '5': 9, '10': 'totpSecret'},
    {'1': 'qr_uri', '3': 2, '4': 1, '5': 9, '10': 'qrUri'},
  ],
};

/// Descriptor for `Setup2FAResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setup2FAResponseDescriptor = $convert.base64Decode(
    'ChBTZXR1cDJGQVJlc3BvbnNlEh8KC3RvdHBfc2VjcmV0GAEgASgJUgp0b3RwU2VjcmV0EhUKBn'
    'FyX3VyaRgCIAEoCVIFcXJVcmk=');

@$core.Deprecated('Use refreshTokenRequestDescriptor instead')
const RefreshTokenRequest$json = {
  '1': 'RefreshTokenRequest',
  '2': [
    {'1': 'refresh_token', '3': 1, '4': 1, '5': 9, '10': 'refreshToken'},
  ],
};

/// Descriptor for `RefreshTokenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List refreshTokenRequestDescriptor = $convert.base64Decode(
    'ChNSZWZyZXNoVG9rZW5SZXF1ZXN0EiMKDXJlZnJlc2hfdG9rZW4YASABKAlSDHJlZnJlc2hUb2'
    'tlbg==');

@$core.Deprecated('Use tokenResponseDescriptor instead')
const TokenResponse$json = {
  '1': 'TokenResponse',
  '2': [
    {'1': 'access_token', '3': 1, '4': 1, '5': 9, '10': 'accessToken'},
    {'1': 'refresh_token', '3': 2, '4': 1, '5': 9, '10': 'refreshToken'},
    {'1': 'expires_at', '3': 3, '4': 1, '5': 3, '10': 'expiresAt'},
  ],
};

/// Descriptor for `TokenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tokenResponseDescriptor = $convert.base64Decode(
    'Cg1Ub2tlblJlc3BvbnNlEiEKDGFjY2Vzc190b2tlbhgBIAEoCVILYWNjZXNzVG9rZW4SIwoNcm'
    'VmcmVzaF90b2tlbhgCIAEoCVIMcmVmcmVzaFRva2VuEh0KCmV4cGlyZXNfYXQYAyABKANSCWV4'
    'cGlyZXNBdA==');
