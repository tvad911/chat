// This is a generated file - do not edit.
//
// Generated from file.proto.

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

@$core.Deprecated('Use requestUploadRequestDescriptor instead')
const RequestUploadRequest$json = {
  '1': 'RequestUploadRequest',
  '2': [
    {'1': 'file_size', '3': 1, '4': 1, '5': 3, '10': 'fileSize'},
    {'1': 'content_type', '3': 2, '4': 1, '5': 9, '10': 'contentType'},
  ],
};

/// Descriptor for `RequestUploadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestUploadRequestDescriptor = $convert.base64Decode(
    'ChRSZXF1ZXN0VXBsb2FkUmVxdWVzdBIbCglmaWxlX3NpemUYASABKANSCGZpbGVTaXplEiEKDG'
    'NvbnRlbnRfdHlwZRgCIAEoCVILY29udGVudFR5cGU=');

@$core.Deprecated('Use requestUploadResponseDescriptor instead')
const RequestUploadResponse$json = {
  '1': 'RequestUploadResponse',
  '2': [
    {'1': 'upload_url', '3': 1, '4': 1, '5': 9, '10': 'uploadUrl'},
    {'1': 'file_id', '3': 2, '4': 1, '5': 9, '10': 'fileId'},
  ],
};

/// Descriptor for `RequestUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestUploadResponseDescriptor = $convert.base64Decode(
    'ChVSZXF1ZXN0VXBsb2FkUmVzcG9uc2USHQoKdXBsb2FkX3VybBgBIAEoCVIJdXBsb2FkVXJsEh'
    'cKB2ZpbGVfaWQYAiABKAlSBmZpbGVJZA==');

@$core.Deprecated('Use confirmUploadRequestDescriptor instead')
const ConfirmUploadRequest$json = {
  '1': 'ConfirmUploadRequest',
  '2': [
    {'1': 'file_id', '3': 1, '4': 1, '5': 9, '10': 'fileId'},
  ],
};

/// Descriptor for `ConfirmUploadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmUploadRequestDescriptor =
    $convert.base64Decode(
        'ChRDb25maXJtVXBsb2FkUmVxdWVzdBIXCgdmaWxlX2lkGAEgASgJUgZmaWxlSWQ=');

@$core.Deprecated('Use confirmUploadResponseDescriptor instead')
const ConfirmUploadResponse$json = {
  '1': 'ConfirmUploadResponse',
  '2': [
    {'1': 'download_url', '3': 1, '4': 1, '5': 9, '10': 'downloadUrl'},
  ],
};

/// Descriptor for `ConfirmUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmUploadResponseDescriptor = $convert.base64Decode(
    'ChVDb25maXJtVXBsb2FkUmVzcG9uc2USIQoMZG93bmxvYWRfdXJsGAEgASgJUgtkb3dubG9hZF'
    'VybA==');

@$core.Deprecated('Use getDownloadURLRequestDescriptor instead')
const GetDownloadURLRequest$json = {
  '1': 'GetDownloadURLRequest',
  '2': [
    {'1': 'file_id', '3': 1, '4': 1, '5': 9, '10': 'fileId'},
  ],
};

/// Descriptor for `GetDownloadURLRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDownloadURLRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXREb3dubG9hZFVSTFJlcXVlc3QSFwoHZmlsZV9pZBgBIAEoCVIGZmlsZUlk');

@$core.Deprecated('Use getDownloadURLResponseDescriptor instead')
const GetDownloadURLResponse$json = {
  '1': 'GetDownloadURLResponse',
  '2': [
    {'1': 'download_url', '3': 1, '4': 1, '5': 9, '10': 'downloadUrl'},
    {'1': 'expires_at', '3': 2, '4': 1, '5': 3, '10': 'expiresAt'},
  ],
};

/// Descriptor for `GetDownloadURLResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDownloadURLResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXREb3dubG9hZFVSTFJlc3BvbnNlEiEKDGRvd25sb2FkX3VybBgBIAEoCVILZG93bmxvYW'
        'RVcmwSHQoKZXhwaXJlc19hdBgCIAEoA1IJZXhwaXJlc0F0');
