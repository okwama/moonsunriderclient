enum Environment { development, staging, production }

class EnvironmentConfig {
  static late Environment _environment;
  static late String _baseUrl;
  static late String _appName;
  static late int _connectionTimeout;
  static late int _receiveTimeout;
  static late bool _enableLogging;

  static void setEnvironment(Environment env) {
    _environment = env;

    switch (env) {
      case Environment.development:
        // Use localhost for development - can be overridden via environment variable
        _baseUrl = const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://192.168.100.2:3000',
        );
        _appName = 'Riders App (Dev)';
        _connectionTimeout = 60000; // 60 seconds
        _receiveTimeout = 60000; // 60 seconds
        _enableLogging = true;
        break;
      case Environment.staging:
        _baseUrl = const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://staging-riders-api.moonsun.com/api',
        );
        _appName = 'Riders App (Staging)';
        _connectionTimeout = 30000;
        _receiveTimeout = 30000;
        _enableLogging = true;
        break;
      case Environment.production:
        _baseUrl = const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://riders-api.moonsun.com/api',
        );
        _appName = 'Riders App';
        _connectionTimeout = 30000;
        _receiveTimeout = 30000;
        _enableLogging = false;
        break;
    }
  }

  static Environment get environment => _environment;
  static String get baseUrl => _baseUrl;
  static String get appName => _appName;
  static Duration get connectionTimeout =>
      Duration(milliseconds: _connectionTimeout);
  static Duration get receiveTimeout => Duration(milliseconds: _receiveTimeout);
  static bool get enableLogging => _enableLogging;

  // Environment checks
  static bool get isDevelopment => _environment == Environment.development;
  static bool get isStaging => _environment == Environment.staging;
  static bool get isProduction => _environment == Environment.production;

  // Feature flags
  static bool get enableCrashlytics => !isDevelopment;
}
