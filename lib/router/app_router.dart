import 'package:go_router/go_router.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/authentication/register_page.dart';
import 'package:test1/router/router_page.dart';
import 'package:test1/pages/home_page.dart';
import 'package:test1/pages/tasks_page.dart';
import 'package:test1/pages/profile_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(path: '/register', builder: (context , state) => RegisterPage()) ,
    StatefulShellRoute.indexedStack( builder:  (context , state , navigationShell){
      return RouterPage(navigationShell: navigationShell);
    },
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home',
          builder: (context , state) => HomePage(),
          )]),
          StatefulShellBranch(routes: [GoRoute(path: '/tasks',
          builder: (context , state) => TasksPage(),
          )]),StatefulShellBranch(routes: [GoRoute(path: '/profile',
          builder: (context , state) => ProfilePage(),
          )]),
        ]
    )
    ],
  );
}
