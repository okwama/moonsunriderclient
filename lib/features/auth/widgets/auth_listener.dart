import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../../../models/models.dart';
import '../../../core/error/app_exception.dart';

class AuthListener extends ConsumerStatefulWidget {
  final Widget child;

  const AuthListener({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AuthListener> createState() => _AuthListenerState();
}

class _AuthListenerState extends ConsumerState<AuthListener> {
  @override
  void initState() {
    super.initState();
    // Listen to auth state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenToAuthChanges();
    });
  }

  void _listenToAuthChanges() {
    ref.listen<AsyncValue<Rider?>>(
      authNotifierProvider,
      (previous, next) {
        next.whenData((rider) {
          if (rider != null) {
            // User is logged in
            print('User logged in: ${rider.name}');
          } else {
            // User is logged out
            print('User logged out');
          }
        });

        if (next.hasError) {
          // Handle auth errors
          final error = next.error;
          print('Auth error: $error');
          if (error is AuthException) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
