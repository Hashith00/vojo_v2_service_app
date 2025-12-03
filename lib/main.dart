import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/router/scaffold_with_navbar.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/home/presentation/screens/ride_details_screen.dart';
import 'features/my_rides/presentation/screens/my_rides_screen.dart';
import 'features/history/presentation/screens/history_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/edit_profile_screen.dart';
import 'features/income/presentation/screens/income_screen.dart';

import 'dart:io';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  HttpOverrides.global = MyHttpOverrides();
  runApp(const VojoServiceApp());
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        // Income Tab (Left Corner)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/income',
              builder: (context, state) => const IncomeScreen(),
            ),
          ],
        ),
        // My Rides Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/my-rides',
              builder: (context, state) => const MyRidesScreen(),
            ),
          ],
        ),
        // Home Tab (Center)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'ride-details',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final ride = state.extra as Map<String, dynamic>;
                    return RideDetailsScreen(ride: ride);
                  },
                ),
              ],
            ),
          ],
        ),
        // History Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        // Profile Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const EditProfileScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

class VojoServiceApp extends StatelessWidget {
  const VojoServiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vojo Rider',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
