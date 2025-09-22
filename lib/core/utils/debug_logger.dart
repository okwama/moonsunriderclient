import 'dart:developer' as developer;
import '../config/environment.dart';

/// A centralized debug logging utility that respects environment settings
class DebugLogger {
  static const String _tag = 'RidersApp';

  /// Log debug information (only in development)
  static void debug(String message, {String? tag}) {
    if (EnvironmentConfig.enableLogging) {
      developer.log(
        message,
        name: tag ?? _tag,
        level: 800, // Debug level
      );
    }
  }

  /// Log information (shown in development and staging)
  static void info(String message, {String? tag}) {
    if (EnvironmentConfig.enableLogging) {
      developer.log(
        message,
        name: tag ?? _tag,
        level: 900, // Info level
      );
    }
  }

  /// Log warnings (shown in all environments)
  static void warning(String message, {String? tag}) {
    developer.log(
      message,
      name: tag ?? _tag,
      level: 1000, // Warning level
    );
  }

  /// Log errors (shown in all environments)
  static void error(String message,
      {Object? error, StackTrace? stackTrace, String? tag}) {
    developer.log(
      message,
      name: tag ?? _tag,
      level: 1200, // Error level
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log authentication events
  static void auth(String message) {
    debug(message, tag: 'Auth');
  }

  /// Log navigation events
  static void navigation(String message) {
    debug(message, tag: 'Navigation');
  }

  /// Log API events
  static void api(String message) {
    debug(message, tag: 'API');
  }

  /// Log order-related events
  static void orders(String message) {
    debug(message, tag: 'Orders');
  }
}
