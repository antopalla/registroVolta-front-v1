import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../providers/auth_provider.dart';

part 'router_service.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (BuildContext context, GoRouterState state) {
      final bool loggedIn = authState.isAuthenticated;
      final bool mustChangePassword = authState.requiresPasswordChange;

      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToChangePassword =
          state.matchedLocation == '/change-password';

      // Regola 1: Se non sei loggato, l'unica pagina che puoi vedere è il login.
      if (!loggedIn && !isGoingToLogin) return '/login';

      // Regola 2: Se sei loggato ma devi cambiare password, sei bloccato in quella pagina.
      if (loggedIn && mustChangePassword && !isGoingToChangePassword)
        return '/change-password';

      // Regola 3: Se sei loggato e ti trovi sulla pagina di login, vai alla home.
      // La HomePage poi deciderà quale dashboard mostrare.
      if (loggedIn && !mustChangePassword && isGoingToLogin) return '/';

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordPage(),
      ),

      // La rotta '/' è ora l'unica destinazione per tutti gli utenti autenticati.
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
    ],
  );
}
