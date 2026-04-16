import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/feeders/presentation/feeders_list_screen.dart';
import '../features/feeders/presentation/feeder_detail_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../shared/scaffold_with_nav.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/profile/data/device_repository.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/auth/data/auth_repository.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider((ref) {
  final devices = ref.watch(registeredDevicesProvider);
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/feeders',
    redirect: (context, state) {
      if (authState.isLoading) return null; // Wait for initial auth check

      final user = authState.valueOrNull;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSigningUp = state.matchedLocation == '/signup';
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isProfileSetup = state.matchedLocation == '/profile-setup';

      // 1. Not logged in -> Must go to Login or Signup
      if (user == null) {
        return (isLoggingIn || isSigningUp) ? null : '/login';
      }

      // 2. Logged in but at Login or Signup -> Go to Feeders
      if (isLoggingIn ||
          isSigningUp ||
          (isProfileSetup && user.displayName != null)) {
        return '/feeders';
      }

      // 4. Logged in but no devices -> Go to Onboarding
      if (devices.isEmpty && !isOnboarding) {
        return '/onboarding';
      }

      // 4. Logged in with devices but at Onboarding -> Go to Feeders
      if (devices.isNotEmpty && isOnboarding) {
        return '/feeders';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return ScaffoldWithNav(child: child);
        },
        routes: [
          GoRoute(
            path: '/feeders',
            builder: (context, state) => const FeedersListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return FeederDetailScreen(feederId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
