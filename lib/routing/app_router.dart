import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/auth_repository.dart';
import '../ui/auth/views/login_screen.dart';
import '../ui/auth/views/register_screen.dart';
import '../ui/home/views/home_screen.dart';
import '../ui/splash/views/splash_screen.dart';
import 'app_routes.dart';

GoRouter createAppRouter(AuthRepository authRepository) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authRepository,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final status = authRepository.status;
      final loc = state.matchedLocation;

      if (status == AuthStatus.unknown) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthRoute =
          loc == AppRoutes.login || loc == AppRoutes.register;
      final isSplash = loc == AppRoutes.splash;

      if (status == AuthStatus.authenticated) {
        if (isAuthRoute || isSplash) return AppRoutes.home;
        return null;
      }

      if (isSplash) return AppRoutes.login;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
}
