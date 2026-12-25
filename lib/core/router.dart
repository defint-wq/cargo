import 'package:go_router/go_router.dart';

import '../models/parcel_status.dart';
import '../screens/add/add_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/parcels/parcels_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/home_shell/home_shell.dart';

final GoRouter appRouter = GoRouter(
  routes: [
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
              path: '/parcels',
              builder: (context, state) => ParcelsScreen(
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
