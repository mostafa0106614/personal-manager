import 'package:go_router/go_router.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/authentication/register_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(path: '/register', builder: (context , state) => RegisterPage())],
  );
}
