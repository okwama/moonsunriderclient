abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const AppException(this.message, {this.code, this.details});

  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  const NetworkException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}

class ApiException extends AppException {
  final int? statusCode;

  const ApiException(
    String message, {
    this.statusCode,
    String? code,
    dynamic details,
  }) : super(message, code: code, details: details);
}

class AuthException extends AppException {
  const AuthException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}

class ValidationException extends AppException {
  final Map<String, List<String>>? errors;

  const ValidationException(
    String message, {
    this.errors,
    String? code,
    dynamic details,
  }) : super(message, code: code, details: details);
}

class CacheException extends AppException {
  const CacheException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}

class LocationException extends AppException {
  const LocationException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}

class PermissionException extends AppException {
  const PermissionException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}

class UnknownException extends AppException {
  const UnknownException(String message, {String? code, dynamic details})
    : super(message, code: code, details: details);
}
