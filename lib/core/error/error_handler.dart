import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/environment.dart';
import 'app_exception.dart';

class ErrorHandler {
  static void handleError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
    bool showSnackBar = true,
  }) {
    // Log error
    _logError(error, stackTrace, context);

    // Convert to AppException if needed
    final appException = _convertToAppException(error);

    // Show user-friendly message
    if (showSnackBar) {
      _showErrorSnackBar(appException);
    }

    // Report to analytics/crashlytics in production
    if (EnvironmentConfig.isProduction) {
      _reportError(appException, stackTrace);
    }
  }

  static void _logError(
    dynamic error,
    StackTrace? stackTrace,
    String? context,
  ) {
    if (EnvironmentConfig.enableLogging) {
      log(
        'Error${context != null ? ' in $context' : ''}: $error',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static AppException _convertToAppException(dynamic error) {
    if (error is AppException) {
      return error;
    }

    if (error is Exception) {
      return UnknownException(error.toString());
    }

    return UnknownException('An unexpected error occurred');
  }

  static void _showErrorSnackBar(AppException exception) {
    // Get the current context
    final context = _getCurrentContext();
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_getUserFriendlyMessage(exception)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  static BuildContext? _getCurrentContext() {
    // This is a simplified approach. In a real app, you might want to use
    // a global navigator key or context provider
    return null;
  }

  static String _getUserFriendlyMessage(AppException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
        return 'No internet connection. Please check your network and try again.';

      case ApiException:
        final apiException = exception as ApiException;
        switch (apiException.statusCode) {
          case 401:
            return 'Session expired. Please login again.';
          case 403:
            return 'You don\'t have permission to perform this action.';
          case 404:
            return 'The requested resource was not found.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return 'Something went wrong. Please try again.';
        }

      case AuthException:
        return 'Authentication failed. Please check your credentials.';

      case ValidationException:
        return 'Please check your input and try again.';

      case CacheException:
        return 'Unable to load cached data. Please refresh.';

      case LocationException:
        return 'Unable to get your location. Please check location permissions.';

      case PermissionException:
        return 'Permission denied. Please grant the required permissions.';

      case UnknownException:
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  static void _reportError(AppException exception, StackTrace? stackTrace) {
    // Report to crashlytics, analytics, etc.
    // This would integrate with Firebase Crashlytics, Sentry, etc.
    if (EnvironmentConfig.enableCrashlytics) {
      // FirebaseCrashlytics.instance.recordError(exception, stackTrace);
    }
  }

  // Helper method to show loading dialog
  static void showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  // Helper method to hide loading dialog
  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  // Helper method to show confirmation dialog
  static Future<bool> showConfirmationDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
