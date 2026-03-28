import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:client/presentation/auth/bloc/auth_bloc.dart';
import 'package:client/presentation/auth/login_screen.dart';
import 'package:client/presentation/auth/register_screen.dart';
import 'package:client/presentation/home/home_screen.dart';
import 'package:client/presentation/chat/chat_screen.dart';

/// App router — redirects to login if unauthenticated.
class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/splash';

      if (authState is AuthInitial || authState is AuthLoading) {
        return isSplash ? null : '/splash';
      }

      if (authState is AuthAuthenticated) {
        return (isAuthRoute || isSplash) ? '/home' : null;
      }

      // Unauthenticated
      return isAuthRoute ? null : '/login';
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          onRegisterTap: () => context.go('/register'),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(
          onLoginTap: () => context.go('/login'),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat/:recipientId',
        builder: (context, state) {
          final recipientId = state.pathParameters['recipientId'] ?? '';
          final recipientName =
              state.uri.queryParameters['name'] ?? 'Unknown';
          final isOnline =
              state.uri.queryParameters['online'] == 'true';
          return ChatScreen(
            recipientId: recipientId,
            recipientName: recipientName,
            isOnline: isOnline,
          );
        },
      ),
    ],
  );
}

/// Minimal splash that triggers session check.
class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthCheckSession());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

/// Converts BLoC stream to Listenable for GoRouter refresh.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
