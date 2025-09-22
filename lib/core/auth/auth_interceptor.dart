import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../utils/debug_logger.dart';

/// Authentication interceptor that handles token refresh and auth errors
class AuthInterceptor extends Interceptor {
  final Ref ref;

  AuthInterceptor(this.ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add current token to request if available
    final token = ref.read(accessTokenProvider);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      DebugLogger.api('Adding auth token to request: ${options.path}');
    } else {
      DebugLogger.warning(
          'No auth token available for request: ${options.path}');
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      DebugLogger.warning(
          '401 Unauthorized received for: ${err.requestOptions.path}');

      try {
        // Try to refresh authentication
        await ref.read(authNotifierProvider.notifier).refreshAuth();

        // Get the new token
        final newToken = ref.read(accessTokenProvider);

        if (newToken != null) {
          DebugLogger.info('Token refreshed, retrying request');

          // Retry the original request with new token
          final retryOptions = err.requestOptions;
          retryOptions.headers['Authorization'] = 'Bearer $newToken';

          try {
            final response = await Dio().fetch(retryOptions);
            handler.resolve(response);
            return;
          } catch (retryError) {
            DebugLogger.error('Retry request failed after token refresh');
          }
        }
      } catch (refreshError) {
        DebugLogger.error('Token refresh failed', error: refreshError);
      }

      // If refresh failed or no new token, logout user
      DebugLogger.warning('Logging out user due to auth failure');
      await ref.read(authNotifierProvider.notifier).logout();
    }

    super.onError(err, handler);
  }
}

/// Factory for creating authenticated Dio instances with proper interceptors
class AuthenticatedApiClientFactory {
  static Dio create(Ref ref) {
    final dio = Dio();

    // Add auth interceptor
    dio.interceptors.add(AuthInterceptor(ref));

    return dio;
  }
}
