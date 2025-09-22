import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../../../models/models.dart';
import '../../../core/error/app_exception.dart';

class AuthService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  AuthService(this._apiClient, this._prefs);

  // Token management
  static const String _tokenKey = 'auth_token';
  static const String _riderDataKey = 'rider_data';

  /// Get stored access token
  String? get accessToken => _prefs.getString(_tokenKey);

  /// Check if user is logged in
  bool get isLoggedIn {
    final hasToken = accessToken != null;
    return hasToken;
  }

  /// Login with phone/contact and password
  Future<LoginResponse> login(String contact, String password) async {
    try {
      final request = LoginRequest(
        identifier: contact,
        password: password,
      );

      final response = await _apiClient.login(request.toJson());
      final loginResponse = LoginResponse.fromJson(response);

      await _storeAuthData(loginResponse);

      return loginResponse;
    } on DioException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      if (isLoggedIn) {
        // Create an authenticated API client for logout
        final token = accessToken;
        if (token != null) {
          final authenticatedApiClient = ApiClientFactory.create(token: token);
          await authenticatedApiClient.logout();
        }
      }
    } catch (e) {
      // Continue with local logout even if API call fails
      print('Logout API call failed: $e');
    } finally {
      // Clear local data
      await _clearAuthData();
    }
  }

  /// Get current rider profile
  Future<Rider> getCurrentRider() async {
    try {
      // Create an authenticated API client for this request
      final token = accessToken;
      if (token == null) {
        throw const AuthException(
          'No authentication token found. Please login again.',
          code: 'NO_TOKEN',
        );
      }

      final authenticatedApiClient = ApiClientFactory.create(token: token);
      final response = await authenticatedApiClient.getRiderProfile();
      return Rider.fromJson(response);
    } on DioException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Get stored rider data from local storage
  Rider? getStoredRider() {
    try {
      final riderData = _prefs.getString(_riderDataKey);
      print('🔐 Auth Service: Stored rider data = $riderData');

      if (riderData != null) {
        final riderMap = Map<String, dynamic>.from(
          jsonDecode(riderData) as Map<String, dynamic>,
        );
        print('🔐 Auth Service: Parsed rider map = $riderMap');
        final rider = Rider.fromJson(riderMap);
        print('🔐 Auth Service: Created rider object: ${rider.name}');
        return rider;
      }
      print('🔐 Auth Service: No stored rider data found');
      return null;
    } catch (e) {
      print('🔐 Auth Service: Error parsing stored rider data: $e');
      // Clear corrupted data
      _prefs.remove(_riderDataKey);
      _prefs.remove(_tokenKey);
      return null;
    }
  }

  /// Clear all stored auth data (for debugging)
  void clearAllStoredData() {
    _prefs.remove(_riderDataKey);
    _prefs.remove(_tokenKey);
    print('🔐 Auth Service: All stored data cleared');
  }

  /// Update device information
  Future<Rider> updateDeviceInfo(String deviceId, String deviceName) async {
    try {
      // Create an authenticated API client for this request
      final token = accessToken;
      if (token == null) {
        throw AuthException(
          'No authentication token found. Please login again.',
          code: 'NO_TOKEN',
        );
      }

      final authenticatedApiClient = ApiClientFactory.create(token: token);
      final response = await authenticatedApiClient.updateDeviceInfo({
        'deviceId': deviceId,
        'deviceName': deviceName,
      });
      return Rider.fromJson(response);
    } on DioException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Store authentication data locally
  Future<void> _storeAuthData(LoginResponse loginResponse) async {
    print(
        '🔐 Auth Service: Storing token: ${loginResponse.accessToken.substring(0, 20)}...');
    print('🔐 Auth Service: Storing rider: ${loginResponse.rider.name}');

    await _prefs.setString(_tokenKey, loginResponse.accessToken);
    final riderJson = jsonEncode(loginResponse.rider.toJson());
    print('🔐 Auth Service: Rider JSON: $riderJson');
    await _prefs.setString(_riderDataKey, riderJson);

    print('🔐 Auth Service: Auth data stored successfully');
  }

  /// Clear authentication data
  Future<void> _clearAuthData() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_riderDataKey);
  }

  /// Handle authentication errors
  AppException _handleAuthError(DioException e) {
    switch (e.type) {
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Authentication failed';

        switch (statusCode) {
          case 401:
            return AuthException(
              'Invalid credentials. Please check your phone number and password.',
              code: 'INVALID_CREDENTIALS',
            );
          case 403:
            return AuthException(
              'Account is disabled. Please contact support.',
              code: 'ACCOUNT_DISABLED',
            );
          case 404:
            return AuthException(
              'Account not found. Please check your phone number.',
              code: 'ACCOUNT_NOT_FOUND',
            );
          default:
            return AuthException(
              message,
              code: 'AUTH_ERROR_$statusCode',
            );
        }

      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AuthException(
          'Connection timeout. Please check your internet connection.',
          code: 'CONNECTION_TIMEOUT',
        );

      case DioExceptionType.connectionError:
        return AuthException(
          'No internet connection. Please check your network.',
          code: 'NO_INTERNET',
        );

      default:
        return AuthException(
          'An unexpected error occurred during authentication.',
          code: 'UNKNOWN_AUTH_ERROR',
        );
    }
  }
}
