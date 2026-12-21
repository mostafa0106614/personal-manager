import 'package:go_router/go_router.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/authentication/register_page.dart';
import 'package:test1/router/router_page.dart';
import 'package:test1/pages/home_page.dart';
import 'package:test1/pages/tasks_page.dart';
import 'package:test1/pages/profile_page.dart';
import 'package:test1/pages/splash_page.dart';
import 'package:test1/pages/task_editor_page.dart';
import 'package:test1/data/task_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:test1/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AuthStatus>(ref.read(authProvider));
  ref.listen(authProvider, (previous, next) {
    authNotifier.value = next;
  });
  final router = GoRouter(
    refreshListenable: authNotifier,
    initialLocation: '/splash',

    redirect: (context, state) {
      final authStatus = authNotifier.value;
      final currentPath = state.matchedLocation;

      if (authStatus == AuthStatus.loading) {
        return currentPath == '/splash' ? null : '/splash';
      }
      if (authStatus == AuthStatus.unauthenticated) {
        if (currentPath == '/login' || currentPath == '/register') {
          return null;
        }
        return '/login';
      }
      if (authStatus == AuthStatus.authenticated ||
          authStatus == AuthStatus.offline) {
        if (currentPath == '/login' ||
            currentPath == '/register' ||
            currentPath == '/splash') {
          return '/home';
        }
        return null;
      }
        if (authStatus == AuthStatus.error) {
          return currentPath == '/splash' ? null : '/splash';
        }

      return null;
    },

    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterPage()),
      GoRoute(
        path: '/task-editor',
        builder: (context, state) => TaskEditorPage(
          task: state.extra is TaskData ? state.extra as TaskData : null,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return RouterPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (context, state) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/tasks', builder: (context, state) => const TasksPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authNotifier.dispose();
  });

  return router;
});
