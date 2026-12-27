import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../models/parcel_status.dart';
import '../screens/add/add_screen.dart';
import '../screens/auth/auth_error_screen.dart';
import '../screens/auth/complete_profile_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/parcels/parcels_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/home_shell/home_shell.dart';

GoRouter createAppRouter(AuthProvider auth) => GoRouter(
  initialLocation: '/loading',
  refreshListenable: auth,
  redirect: (context, state) {
    final location = state.matchedLocation;
    if (auth.isInitializing) {
      return location == '/loading' ? null : '/loading';
    }
    if (auth.hasAccountError) {
      return location == '/auth-error' ? null : '/auth-error';
    }
    if (!auth.isSignedIn) {
      return location == '/login' ? null : '/login';
    }
    if (auth.needsProfile) {
      return location == '/complete-profile' ? null : '/complete-profile';
    }
    if (location == '/loading' ||
        location == '/login' ||
        location == '/complete-profile' ||
        location == '/auth-error') {
      return '/';
    }
    if (location == '/add') return auth.isAdmin ? '/admin/cargo' : '/';
    if (location.startsWith('/admin') && !auth.isAdmin) return '/cargo';
    if (location == '/cargo' && auth.isAdmin) return '/admin/cargo';
    return null;
  },
  routes: [
    GoRoute(
      path: '/loading',
      builder: (context, state) =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/complete-profile',
      builder: (context, state) => const CompleteProfileScreen(),
    ),
    GoRoute(
      path: '/auth-error',
      builder: (context, state) => const AuthErrorScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          HomeShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cargo',
              builder: (context, state) => ParcelsScreen(
                isAdmin: false,
                group: ParcelStatusGroup.values
                    .where(
                      (group) =>
                          group.name == state.uri.queryParameters['group'],
                    )
                    .firstOrNull,
                trackingId: state.uri.queryParameters['tracking'],
              ),
            ),
            GoRoute(
              path: '/parcels',
              builder: (context, state) => ParcelsScreen(
                isAdmin: false,
                group: ParcelStatusGroup.values
                    .where(
                      (group) =>
                          group.name == state.uri.queryParameters['group'],
                    )
                    .firstOrNull,
                trackingId: state.uri.queryParameters['tracking'],
              ),
            ),
            GoRoute(
              path: '/admin/cargo',
              builder: (context, state) => ParcelsScreen(
                isAdmin: true,
                group: ParcelStatusGroup.values
                    .where(
                      (group) =>
                          group.name == state.uri.queryParameters['group'],
                    )
                    .firstOrNull,
                trackingId: state.uri.queryParameters['tracking'],
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/add',
              builder: (context, state) => const AddScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
