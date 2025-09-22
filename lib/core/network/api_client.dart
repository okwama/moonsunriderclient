import 'package:dio/dio.dart';
import '../config/environment.dart';
import 'auth_interceptor.dart';
import '../error/app_exception.dart';

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  // Auth endpoints
  Future<dynamic> login(Map<String, dynamic> credentials) async {
    final response = await _dio.post('/riders/login', data: credentials);
    return response.data;
  }

  Future<dynamic> logout() async {
    final response = await _dio.post('/riders/logout');
    return response.data;
  }

  // Rider endpoints
  Future<dynamic> getRiderProfile() async {
    final response = await _dio.get('/riders/profile');
    return response.data;
  }

  Future<dynamic> updateDeviceInfo(Map<String, dynamic> deviceInfo) async {
    final response = await _dio.put('/riders/device-info', data: deviceInfo);
    return response.data;
  }

  Future<dynamic> getDeliveryHistory() async {
    final response = await _dio.get('/riders/delivery-history');
    return response.data;
  }

  // Orders endpoints
  Future<dynamic> getAssignedOrders() async {
    final response = await _dio.get('/orders/assigned');
    return response.data;
  }

  Future<dynamic> getOrderById(int orderId) async {
    final response = await _dio.get('/orders/$orderId');
    return response.data;
  }

  Future<dynamic> updateOrderStatus(
      int orderId, Map<String, dynamic> statusData) async {
    final response =
        await _dio.put('/orders/$orderId/status', data: statusData);
    return response.data;
  }

  Future<dynamic> startDelivery(int orderId) async {
    final response = await _dio.post('/orders/$orderId/start-delivery');
    return response.data;
  }

  Future<dynamic> completeDelivery(
      int orderId, Map<String, dynamic> deliveryData) async {
    final response = await _dio.post('/orders/$orderId/complete-delivery',
        data: deliveryData);
    return response.data;
  }

  Future<dynamic> getOrdersDeliveryHistory() async {
    final response = await _dio.get('/orders/delivery-history');
    return response.data;
  }
}

class ApiClientFactory {
  static ApiClient create({String? token}) {
    final dio = Dio();

    // Base configuration
    dio.options.baseUrl = EnvironmentConfig.baseUrl;
    dio.options.connectTimeout = EnvironmentConfig.connectionTimeout;
    dio.options.receiveTimeout = EnvironmentConfig.receiveTimeout;
    dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Configure Dio to accept 200, 201, and other success status codes
    dio.options.validateStatus = (status) {
      return status != null && (status >= 200 && status < 300) || status == 201;
    };

    // Add auth token if provided
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }

    // Add interceptors
    dio.interceptors.addAll([
      _LoggingInterceptor(),
      _ErrorInterceptor(),
      ApiAuthInterceptor(), // New auth interceptor with automatic refresh
      _RetryInterceptor(),
    ]);

    return ApiClient(dio);
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (EnvironmentConfig.enableLogging) {
      print('🌐 API Request: ${options.method} ${options.path}');
      print('📦 Headers: ${options.headers}');
      if (options.data != null) {
        print('📄 Body: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (EnvironmentConfig.enableLogging) {
      print(
        '✅ API Response: ${response.statusCode} ${response.requestOptions.path}',
      );
      print('📄 Data: ${response.data}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (EnvironmentConfig.enableLogging) {
      print(
        '❌ API Error: ${err.response?.statusCode} ${err.requestOptions.path}',
      );
      print('📄 Error: ${err.message}');
      print('📄 Response: ${err.response?.data}');
    }
    handler.next(err);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppException exception;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        exception = const NetworkException(
          'Connection timeout. Please check your internet connection.',
        );
        break;

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;

        switch (statusCode) {
          case 400:
            exception = ValidationException(
              data?['message'] ?? 'Bad request',
              errors: data?['errors'],
            );
            break;
          case 401:
            exception = const AuthException(
              'Authentication failed. Please login again.',
            );
            break;
          case 403:
            exception = const AuthException(
              'You don\'t have permission to perform this action.',
            );
            break;
          case 404:
            exception = const ApiException(
              'Resource not found.',
              statusCode: 404,
            );
            break;
          case 500:
            exception = const ApiException(
              'Server error. Please try again later.',
              statusCode: 500,
            );
            break;
          default:
            exception = ApiException(
              data?['message'] ?? 'An error occurred',
              statusCode: statusCode,
            );
        }
        break;

      case DioExceptionType.cancel:
        exception = const NetworkException('Request was cancelled.');
        break;

      case DioExceptionType.connectionError:
        exception = const NetworkException(
          'No internet connection. Please check your network.',
        );
        break;

      case DioExceptionType.badCertificate:
        exception = const NetworkException('SSL certificate error.');
        break;

      case DioExceptionType.unknown:
      default:
        exception = const UnknownException('An unexpected error occurred.');
    }

    // Replace the error with our custom exception
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: exception,
        type: err.type,
        response: err.response,
      ),
    );
  }
}

class _AuthInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 errors by clearing auth token and redirecting to login
    if (err.response?.statusCode == 401) {
      // Clear stored token
      // Navigate to login screen
      // This would typically be handled by an auth provider
    }
    handler.next(err);
  }
}

class _RetryInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Retry logic for network errors and 500 errors
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.response?.statusCode == 500) {
      final requestOptions = err.requestOptions;
      final retryCount = requestOptions.extra['retryCount'] ?? 0;

      if (retryCount < 3) {
        // Wait before retrying
        await Future.delayed(Duration(seconds: (retryCount + 1) * 2));

        // Update retry count
        requestOptions.extra['retryCount'] = retryCount + 1;

        // Retry the request
        try {
          final response = await Dio().fetch(requestOptions);
          handler.resolve(response);
          return;
        } catch (retryError) {
          // If retry fails, continue with original error
          handler.next(err);
          return;
        }
      }
    }

    handler.next(err);
  }
}
