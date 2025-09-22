import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../utils/debug_logger.dart';

/// Global reference to Riverpod container for interceptors
/// This will be set in main.dart
ProviderContainer? globalProviderContainer;

/// Authentication interceptor that handles automatic token refresh
class ApiAuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (globalProviderContainer != null) {
      final token = globalProviderContainer!.read(accessTokenProvider);
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
        DebugLogger.api('Added auth token to ${options.path}');
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && globalProviderContainer != null) {
      DebugLogger.warning('401 error detected, attempting token refresh');

      try {
        // Try to refresh the authentication
        await globalProviderContainer!
            .read(authNotifierProvider.notifier)
            .refreshAuth();

        // Get the potentially refreshed token
        final newToken = globalProviderContainer!.read(accessTokenProvider);

        if (newToken != null &&
            newToken !=
                err.requestOptions.headers['Authorization']
                    ?.toString()
                    .substring(7)) {
          DebugLogger.info('Token refreshed, retrying request');

          // Clone the original request with new token
          final retryOptions = err.requestOptions.copyWith();
          retryOptions.headers['Authorization'] = 'Bearer $newToken';

          try {
            final response = await Dio().fetch(retryOptions);
            handler.resolve(response);
            return;
          } catch (retryError) {
            DebugLogger.error('Retry failed after token refresh');
          }
        } else {
          DebugLogger.warning('No new token available after refresh attempt');
        }
      } catch (refreshError) {
        DebugLogger.error('Token refresh failed', error: refreshError);
        // Force logout on refresh failure
        await globalProviderContainer!
            .read(authNotifierProvider.notifier)
            .logout();
      }
    }

    handler.next(err);
  }
}

/// Extension to copy request options
extension RequestOptionsCopy on RequestOptions {
  RequestOptions copyWith() {
    return RequestOptions(
      path: path,
      method: method,
      data: data,
      queryParameters: queryParameters,
      headers: Map.from(headers),
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      extra: extra,
      responseType: responseType,
      receiveDataWhenStatusError: receiveDataWhenStatusError,
      followRedirects: followRedirects,
      maxRedirects: maxRedirects,
      persistentConnection: persistentConnection,
      requestEncoder: requestEncoder,
      responseDecoder: responseDecoder,
      listFormat: listFormat,
    );
  }
}
