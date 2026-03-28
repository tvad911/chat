import 'package:equatable/equatable.dart';

/// User entity used across the app.
class User extends Equatable {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String status; // active, suspended
  final bool isOnline;

  const User({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.status = 'active',
    this.isOnline = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] as String? ?? json['id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String? ?? json['username'] as String,
      avatarUrl: json['avatar_url'] as String?,
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'status': status,
      };

  User copyWith({
    String? displayName,
    String? avatarUrl,
    String? status,
    bool? isOnline,
  }) {
    return User(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [id, username, displayName, avatarUrl, status, isOnline];
}
