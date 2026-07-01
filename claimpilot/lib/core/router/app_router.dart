import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/claims/claims_list_screen.dart';
import '../../features/claims/claim_detail_screen.dart';
import '../../features/analysis/ocr_result_screen.dart';
import '../../features/analysis/ai_analysis_screen.dart';
import '../../features/profile/profile_screen.dart';

/// Provider for the [GoRouter] navigation layer.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/claims',
        builder: (context, state) => const ClaimsListScreen(),
      ),
      GoRoute(
        path: '/claims/:id',
        builder: (context, state) {
          final claimId = state.pathParameters['id'] ?? '';
          return ClaimDetailScreen(claimId: claimId);
        },
      ),
      GoRoute(
        path: '/ocr/:docId',
        builder: (context, state) {
          final docId = state.pathParameters['docId'] ?? '';
          return OCRResultScreen(documentId: docId);
        },
      ),
      GoRoute(
        path: '/analysis/:claimId',
        builder: (context, state) {
          final claimId = state.pathParameters['claimId'] ?? '';
          return AIAnalysisScreen(claimId: claimId);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    // Redirect logic based on Auth Status
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final status = authState.status;

      final goingToLogin = state.matchedLocation == '/login';
      final goingToRegister = state.matchedLocation == '/register';
      final goingToSplash = state.matchedLocation == '/splash';

      // 1. Initial State: Stay on splash until check is done
      if (status == AuthStatus.initial && !goingToSplash) {
        return '/splash';
      }

      // 2. Unauthenticated: Redirect to login from protected views
      if (status == AuthStatus.unauthenticated) {
        if (!goingToLogin && !goingToRegister) {
          return '/login';
        }
        return null;
      }

      // 3. Authenticated: Redirect from login/register/splash to dashboard
      if (status == AuthStatus.authenticated) {
        if (goingToLogin || goingToRegister || goingToSplash) {
          return '/dashboard';
        }
        return null;
      }

      return null;
    },
    // Listen to changes in authProvider to trigger redirects
    refreshListenable: _RiverpodRouterRefreshListenable(ref),
  );
});

/// A [Listenable] helper that bridge Riverpod providers to GoRouter's refresh.
class _RiverpodRouterRefreshListenable extends ChangeNotifier {
  _RiverpodRouterRefreshListenable(Ref ref) {
    ref.listen<AuthState>(
      authProvider,
      (previous, next) {
        if (previous?.status != next.status) {
          notifyListeners();
        }
      },
    );
  }
}
