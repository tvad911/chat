// This is a generated file - do not edit.
//
// Generated from chat.proto.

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

@$core.Deprecated('Use messageTypeDescriptor instead')
const MessageType$json = {
  '1': 'MessageType',
  '2': [
    {'1': 'TEXT', '2': 0},
    {'1': 'IMAGE', '2': 1},
    {'1': 'VIDEO', '2': 2},
    {'1': 'AUDIO', '2': 3},
    {'1': 'FILE', '2': 4},
    {'1': 'VOICE_NOTE', '2': 5},
  ],
};

/// Descriptor for `MessageType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List messageTypeDescriptor = $convert.base64Decode(
    'CgtNZXNzYWdlVHlwZRIICgRURVhUEAASCQoFSU1BR0UQARIJCgVWSURFTxACEgkKBUFVRElPEA'
    'MSCAoERklMRRAEEg4KClZPSUNFX05PVEUQBQ==');

@$core.Deprecated('Use ackStatusDescriptor instead')
const AckStatus$json = {
  '1': 'AckStatus',
  '2': [
    {'1': 'SENT', '2': 0},
    {'1': 'DELIVERED', '2': 1},
    {'1': 'READ', '2': 2},
  ],
};

/// Descriptor for `AckStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List ackStatusDescriptor = $convert.base64Decode(
    'CglBY2tTdGF0dXMSCAoEU0VOVBAAEg0KCURFTElWRVJFRBABEggKBFJFQUQQAg==');

@$core.Deprecated('Use encryptedMessageDescriptor instead')
const EncryptedMessage$json = {
  '1': 'EncryptedMessage',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'sender_id', '3': 2, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'receiver_id', '3': 3, '4': 1, '5': 9, '10': 'receiverId'},
    {'1': 'group_id', '3': 4, '4': 1, '5': 9, '10': 'groupId'},
    {'1': 'cipher_text', '3': 5, '4': 1, '5': 12, '10': 'cipherText'},
    {'1': 'iv', '3': 6, '4': 1, '5': 12, '10': 'iv'},
    {'1': 'timestamp', '3': 7, '4': 1, '5': 3, '10': 'timestamp'},
    {
      '1': 'type',
      '3': 8,
      '4': 1,
      '5': 14,
      '6': '.goshield.chat.MessageType',
      '10': 'type'
    },
    {'1': 'ttl', '3': 9, '4': 1, '5': 5, '10': 'ttl'},
    {'1': 'reply_to_id', '3': 10, '4': 1, '5': 9, '10': 'replyToId'},
  ],
};

/// Descriptor for `EncryptedMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List encryptedMessageDescriptor = $convert.base64Decode(
    'ChBFbmNyeXB0ZWRNZXNzYWdlEh0KCm1lc3NhZ2VfaWQYASABKAlSCW1lc3NhZ2VJZBIbCglzZW'
    '5kZXJfaWQYAiABKAlSCHNlbmRlcklkEh8KC3JlY2VpdmVyX2lkGAMgASgJUgpyZWNlaXZlcklk'
    'EhkKCGdyb3VwX2lkGAQgASgJUgdncm91cElkEh8KC2NpcGhlcl90ZXh0GAUgASgMUgpjaXBoZX'
    'JUZXh0Eg4KAml2GAYgASgMUgJpdhIcCgl0aW1lc3RhbXAYByABKANSCXRpbWVzdGFtcBIuCgR0'
    'eXBlGAggASgOMhouZ29zaGllbGQuY2hhdC5NZXNzYWdlVHlwZVIEdHlwZRIQCgN0dGwYCSABKA'
    'VSA3R0bBIeCgtyZXBseV90b19pZBgKIAEoCVIJcmVwbHlUb0lk');

@$core.Deprecated('Use messageAckDescriptor instead')
const MessageAck$json = {
  '1': 'MessageAck',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {
      '1': 'status',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.goshield.chat.AckStatus',
      '10': 'status'
    },
    {'1': 'timestamp', '3': 3, '4': 1, '5': 3, '10': 'timestamp'},
  ],
};

/// Descriptor for `MessageAck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageAckDescriptor = $convert.base64Decode(
    'CgpNZXNzYWdlQWNrEh0KCm1lc3NhZ2VfaWQYASABKAlSCW1lc3NhZ2VJZBIwCgZzdGF0dXMYAi'
    'ABKA4yGC5nb3NoaWVsZC5jaGF0LkFja1N0YXR1c1IGc3RhdHVzEhwKCXRpbWVzdGFtcBgDIAEo'
    'A1IJdGltZXN0YW1w');

@$core.Deprecated('Use typingIndicatorDescriptor instead')
const TypingIndicator$json = {
  '1': 'TypingIndicator',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'conversation_id', '3': 2, '4': 1, '5': 9, '10': 'conversationId'},
    {'1': 'is_typing', '3': 3, '4': 1, '5': 8, '10': 'isTyping'},
  ],
};

/// Descriptor for `TypingIndicator`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List typingIndicatorDescriptor = $convert.base64Decode(
    'Cg9UeXBpbmdJbmRpY2F0b3ISFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEicKD2NvbnZlcnNhdG'
    'lvbl9pZBgCIAEoCVIOY29udmVyc2F0aW9uSWQSGwoJaXNfdHlwaW5nGAMgASgIUghpc1R5cGlu'
    'Zw==');

@$core.Deprecated('Use presenceUpdateDescriptor instead')
const PresenceUpdate$json = {
  '1': 'PresenceUpdate',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'is_online', '3': 2, '4': 1, '5': 8, '10': 'isOnline'},
    {'1': 'last_seen', '3': 3, '4': 1, '5': 3, '10': 'lastSeen'},
  ],
};

/// Descriptor for `PresenceUpdate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List presenceUpdateDescriptor = $convert.base64Decode(
    'Cg5QcmVzZW5jZVVwZGF0ZRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSGwoJaXNfb25saW5lGA'
    'IgASgIUghpc09ubGluZRIbCglsYXN0X3NlZW4YAyABKANSCGxhc3RTZWVu');
