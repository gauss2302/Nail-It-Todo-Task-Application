import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_it/core/analytics/analytics_navigator_observer.dart';
import 'package:nail_it/core/widgets/navbar.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/features/auth/presentation/pages/sign_in_screen.dart';
import 'package:nail_it/features/auth/presentation/pages/sign_up_screen.dart';
import 'package:nail_it/features/home/presentation/pages/home_screen.dart';
import 'package:nail_it/features/profile/presentation/pages/my_profile_screen.dart';
import 'package:nail_it/features/tasks/presentation/pages/planning_adhd_screen.dart';
import 'package:nail_it/features/tasks/presentation/pages/task_screen.dart';

/// Route path constants and deep-link friendly names.
abstract class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/';
  static const tasks = '/tasks';
  static const planningTips = '/planning-tips';
  static const profile = '/profile';
}

String? _authRedirect(BuildContext context, GoRouterState state) {
  final authState = context.read<AuthBloc>().state;
  final isLoggedIn = authState is AuthAuthenticated;
  final path = state.uri.path;

  final isAuthRoute = path == AppRoutes.login || path == AppRoutes.register;

  if (!isLoggedIn && !isAuthRoute) {
    return AppRoutes.login;
  }

  if (isLoggedIn && isAuthRoute) {
    return AppRoutes.home;
  }

  return null;
}

/// GoRouter with auth guard and [refreshListenable] for session changes.
class AppRouter {
  AppRouter({required Listenable refreshListenable})
      : router = GoRouter(
          navigatorKey: _rootNavigatorKey,
          initialLocation: AppRoutes.home,
          debugLogDiagnostics: true,
          refreshListenable: refreshListenable,
          observers: [AnalyticsNavigatorObserver()],
          redirect: _authRedirect,
          routes: [
            GoRoute(
              path: AppRoutes.login,
              name: 'login',
              builder: (context, state) => const SignInScreen(),
            ),
            GoRoute(
              path: AppRoutes.register,
              name: 'register',
              builder: (context, state) => const SignUpScreen(),
            ),
            ShellRoute(
              navigatorKey: _shellNavigatorKey,
              builder: (context, state, child) {
                return ScaffoldWithNavBar(child: child);
              },
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  name: 'home',
                  builder: (context, state) => const MyHomeScreen(),
                ),
                GoRoute(
                  path: AppRoutes.tasks,
                  name: 'tasks',
                  builder: (context, state) => const TaskScreen(),
                ),
                GoRoute(
                  path: AppRoutes.profile,
                  name: 'profile',
                  builder: (context, state) => const MyProfilePage(),
                ),
                GoRoute(
                  path: AppRoutes.planningTips,
                  name: 'planningTips',
                  builder: (context, state) => const PlanningAdhdScreen(),
                ),
              ],
            ),
          ],
        );

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  final GoRouter router;
}
