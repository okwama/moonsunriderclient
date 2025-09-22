import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../../../core/network/api_client.dart';
import '../../../models/models.dart';
import '../../../core/error/app_exception.dart';

// Provider for SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences provider not yet implemented');
});

// Provider for base ApiClient (without auth)
final baseApiClientProvider = Provider<ApiClient>((ref) {
  return ApiClientFactory.create();
});

// Provider for AuthService (uses base client for login, authenticated for profile operations)
final authServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.read(baseApiClientProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  return AuthService(apiClient, prefs);
});

// Provider for authenticated AuthService operations
final authenticatedAuthServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.read(authenticatedApiClientProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  return AuthService(apiClient, prefs);
});

// Auth State Notifier
class AuthNotifier extends StateNotifier<AsyncValue<Rider?>> {
  final AuthService _authService;
  final Ref _ref;

  AuthNotifier(this._authService, this._ref)
      : super(const AsyncValue.loading()) {
    _initializeAuth();
  }

  /// Initialize authentication state
  Future<void> _initializeAuth() async {
    print('🔐 Auth Provider: Initializing auth state...');
    try {
      print(
          '🔐 Auth Service: isLoggedIn check - hasToken: ${_authService.isLoggedIn}');
      if (_authService.isLoggedIn) {
        print('🔐 Auth Provider: User is logged in, checking stored data...');
        // Try to get current rider from stored data first
        final storedRider = _authService.getStoredRider();

        if (storedRider != null) {
          print('🔐 Auth Provider: Found stored rider: ${storedRider.name}');
          state = AsyncValue.data(storedRider);
        }

        // Then validate with server using authenticated service
        try {
          print('🔐 Auth Provider: Validating with server...');
          final authenticatedService =
              _ref.read(authenticatedAuthServiceProvider);
          final rider = await authenticatedService.getCurrentRider();
          print(
              '🔐 Auth Provider: Server validation successful: ${rider.name}');
          state = AsyncValue.data(rider);
        } catch (error, stack) {
          print('🔐 Auth Provider: Server validation failed: $error');
          // Only logout for actual auth failures, not network issues
          if (error is AuthException &&
              (error.code == 'NO_TOKEN' || error.code == 'INVALID_TOKEN')) {
            print('🔐 Auth Provider: Auth token issue, logging out');
            await logout();
          } else if (error.toString().contains('401') ||
              error.toString().contains('Unauthorized')) {
            print('🔐 Auth Provider: Unauthorized error, logging out');
            await logout();
          } else {
            print(
                '🔐 Auth Provider: Network/server error, keeping user logged in');
            // For network errors, keep the stored rider data but show error state
            if (storedRider != null) {
              state = AsyncValue.data(storedRider);
            } else {
              state = AsyncValue.error(error, stack);
            }
          }
        }
      } else {
        print('🔐 Auth Provider: Not logged in, setting state to null');
        state = const AsyncValue.data(null);
      }
    } catch (error, stack) {
      print('🔐 Auth Provider: Initialization error: $error');
      state = AsyncValue.error(error, stack);
    }
  }

  /// Login with credentials
  Future<void> login(String contact, String password) async {
    print('🔐 Auth Provider: 🚀 Starting login process...');
    print('🔐 Auth Provider: Contact: $contact');

    // Prevent multiple login attempts
    if (state.isLoading) {
      print('🔐 Auth Provider: ⚠️ Login already in progress, skipping...');
      return;
    }

    print('🔐 Auth Provider: 📞 Calling AuthService.login()...');
    state = const AsyncValue.loading();

    try {
      final loginResponse = await _authService.login(contact, password);
      print('🔐 Auth Provider: ✅ Login successful!');
      print('🔐 Auth Provider: Rider: ${loginResponse.rider.name}');
      print('🔐 Auth Provider: Setting state to rider data...');
      state = AsyncValue.data(loginResponse.rider);
      print('🔐 Auth Provider: ✅ State updated successfully');
      print('🔐 Auth Provider: Current state: $state');
      print(
          '🔐 Auth Provider: 🎉 Login complete - AuthWrapper will now redirect to Home!');
    } catch (error, stack) {
      print('🔐 Auth Provider: ❌ Login failed: $error');
      state = AsyncValue.error(error, stack);
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (error) {
      // Continue with local logout even if API call fails
      print('Logout API call failed: $error');
    } finally {
      // Always clear local state
      state = const AsyncValue.data(null);
    }
  }

  /// Update device information
  Future<void> updateDeviceInfo(String deviceId, String deviceName) async {
    try {
      final updatedRider =
          await _authService.updateDeviceInfo(deviceId, deviceName);
      state = AsyncValue.data(updatedRider);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
      rethrow;
    }
  }

  /// Refresh authentication state
  Future<void> refreshAuth() async {
    try {
      if (_authService.isLoggedIn) {
        // Use authenticated service for profile operations
        final authenticatedService =
            _ref.read(authenticatedAuthServiceProvider);
        final rider = await authenticatedService.getCurrentRider();
        state = AsyncValue.data(rider);
      }
    } catch (error, stack) {
      print('🔐 Auth Provider: Refresh failed: $error');
      // If refresh fails, logout
      await logout();
    }
  }

  /// Get current rider
  Rider? get currentRider => state.value;

  /// Check if user is logged in
  bool get isLoggedIn => currentRider != null;

  /// Get access token
  String? get accessToken => _authService.accessToken;

  /// Check if auth state is loading
  bool get isLoading => state.isLoading;

  /// Check if auth state has error
  bool get hasError => state.hasError;

  /// Get auth error
  Object? get error => state.error;
}

// Provider for AuthNotifier
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<Rider?>>((ref) {
  final authService = ref.read(authServiceProvider);
  return AuthNotifier(authService, ref);
});

// Provider for current rider
final currentRiderProvider = Provider<Rider?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.value;
});

// Provider for login status
final isLoggedInProvider = Provider<bool>((ref) {
  final rider = ref.watch(currentRiderProvider);
  return rider != null;
});

// Provider for access token
final accessTokenProvider = Provider<String?>((ref) {
  final authService = ref.read(authServiceProvider);
  return authService.accessToken;
});

// Provider for authenticated API client
final authenticatedApiClientProvider = Provider<ApiClient>((ref) {
  final token = ref.watch(accessTokenProvider);
  return ApiClientFactory.create(token: token);
});

// Provider for auth loading state
final authLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.isLoading;
});

// Provider for auth error state
final authErrorProvider = Provider<Object?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.error;
});

// Provider for auth error message
final authErrorMessageProvider = Provider<String?>((ref) {
  final error = ref.watch(authErrorProvider);
  if (error is AuthException) {
    return error.message;
  } else if (error is NetworkException) {
    return error.message;
  } else if (error != null) {
    return error.toString();
  }
  return null;
});
