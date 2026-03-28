part of 'auth_bloc.dart';

/// Auth events
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthCheckSession extends AuthEvent {
  const AuthCheckSession();
}

final class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  const AuthLoginRequested({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

final class AuthRegisterRequested extends AuthEvent {
  final String username;
  final String password;
  final String displayName;

  const AuthRegisterRequested({
    required this.username,
    required this.password,
    required this.displayName,
  });

  @override
  List<Object?> get props => [username, password, displayName];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
