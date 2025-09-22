import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';

/// Authentication guard that protects routes requiring authentication
class AuthGuard extends ConsumerWidget {
  final Widget child;
  final bool requireAuth;
  final Widget? fallback;

  const AuthGuard({
    super.key,
    required this.child,
    this.requireAuth = true,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    return authState.when(
      data: (rider) {
        if (requireAuth && rider == null) {
          // User not authenticated, show fallback or login screen
          return fallback ?? const LoginScreen();
        }

        if (!requireAuth && rider != null) {
          // User authenticated but accessing public route (like login)
          // Stay on the public route (don't auto-redirect)
          return child;
        }

        // Show the protected content
        return child;
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) {
        // For auth errors, show error but don't force logout unless it's an auth-specific error
        if (requireAuth) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 64, color: Colors.orange),
                  const SizedBox(height: 16),
                  const Text('Connection Error'),
                  const SizedBox(height: 8),
                  const Text(
                      'Unable to verify authentication. Check your connection.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Retry authentication
                      ref.invalidate(authNotifierProvider);
                    },
                    child: const Text('Retry'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      // Manual logout option
                      ref.read(authNotifierProvider.notifier).logout();
                    },
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ),
          );
        } else {
          // For public routes, show the content regardless of auth errors
          return child;
        }
      },
    );
  }
}

/// Protected route wrapper that requires authentication
class ProtectedRoute extends StatelessWidget {
  final Widget child;
  final String? redirectTo;

  const ProtectedRoute({
    super.key,
    required this.child,
    this.redirectTo,
  });

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      requireAuth: true,
      child: child,
    );
  }
}

/// Public route wrapper for routes that don't require authentication
class PublicRoute extends StatelessWidget {
  final Widget child;

  const PublicRoute({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      requireAuth: false,
      child: child,
    );
  }
}
