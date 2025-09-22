import 'package:dio/dio.dart';
import '../../../models/models.dart';
import '../../../core/network/api_client.dart';

class OrdersService {
  final ApiClient _apiClient;

  OrdersService(this._apiClient);

  /// Get assigned orders for the current rider
  Future<List<SalesOrder>> getAssignedOrders() async {
    try {
      final response = await _apiClient.getAssignedOrders();
      print('📦 OrdersService: Raw response type: ${response.runtimeType}');
      print('📦 OrdersService: Raw response: $response');

      if (response is! List) {
        print(
            '❌ OrdersService: Response is not a List, it\'s: ${response.runtimeType}');
        return [];
      }

      final orders = response.map((json) {
        print('📦 OrdersService: Parsing order JSON: $json');
        print('📦 OrdersService: Order JSON type: ${json.runtimeType}');
        try {
          final order = SalesOrder.fromJson(json);
          print(
              '📦 OrdersService: Successfully parsed order - ID: ${order.id}, Status: "${order.status}", SO Number: ${order.soNumber}');
          return order;
        } catch (e) {
          print('❌ OrdersService: Error parsing order: $e');
          print('❌ OrdersService: Problematic JSON: $json');
          rethrow;
        }
      }).toList();

      print('📦 OrdersService: Successfully parsed ${orders.length} orders');
      return orders;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      print('❌ OrdersService: Unexpected error: $e');
      rethrow;
    }
  }

  /// Get order by ID
  Future<SalesOrder> getOrderById(int orderId) async {
    try {
      final response = await _apiClient.getOrderById(orderId);
      print('📦 OrdersService: getOrderById raw response: $response');
      print('📦 OrdersService: Items in response: ${response['items']}');

      final order = SalesOrder.fromJson(response);
      print('📦 OrdersService: Parsed order items: ${order.items}');
      print('📦 OrdersService: Items length: ${order.items?.length ?? 0}');

      return order;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update order status
  Future<SalesOrder> updateOrderStatus(
    int orderId,
    UpdateOrderStatusRequest request,
  ) async {
    try {
      final response = await _apiClient.updateOrderStatus(
        orderId,
        request.toJson(),
      );
      return SalesOrder.fromJson(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Start delivery for an order
  Future<SalesOrder> startDelivery(int orderId) async {
    try {
      final response = await _apiClient.startDelivery(orderId);
      return SalesOrder.fromJson(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Complete delivery for an order
  Future<SalesOrder> completeDelivery(
    int orderId,
    CompleteDeliveryRequest request,
  ) async {
    try {
      final response = await _apiClient.completeDelivery(
        orderId,
        request.toJson(),
      );
      return SalesOrder.fromJson(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get delivery history for the current rider
  Future<List<SalesOrder>> getDeliveryHistory() async {
    try {
      final response = await _apiClient.getDeliveryHistory();
      return (response as List)
          .map((json) => SalesOrder.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get orders with pagination and filtering
  /// Note: This method requires the corresponding API endpoint to be implemented
  Future<PaginatedResponse<SalesOrder>> getOrders({
    PaginationParams? params,
    String? status,
  }) async {
    // TODO: Implement when the API endpoint is available
    throw UnimplementedError('getOrders method not yet implemented');
  }

  /// Filter orders by status
  List<SalesOrder> filterOrdersByStatus(
    List<SalesOrder> orders,
    String status,
  ) {
    if (status.toLowerCase() == 'all') {
      return orders;
    }

    return orders
        .where((order) => order.status?.toLowerCase() == status.toLowerCase())
        .toList();
  }

  /// Search orders by client name or order number
  List<SalesOrder> searchOrders(
    List<SalesOrder> orders,
    String query,
  ) {
    if (query.isEmpty) return orders;

    final lowercaseQuery = query.toLowerCase();
    return orders.where((order) {
      return order.soNumber?.toLowerCase().contains(lowercaseQuery) == true ||
          order.client?.name?.toLowerCase().contains(lowercaseQuery) == true ||
          order.recepientsName?.toLowerCase().contains(lowercaseQuery) == true;
    }).toList();
  }

  /// Get orders statistics
  Map<String, int> getOrderStatistics(List<SalesOrder> orders) {
    print(
        '📊 OrdersService: Calculating statistics for ${orders.length} orders');

    final stats = <String, int>{
      'total': orders.length,
      'pending': 0,
      'in_progress': 0,
      'completed': 0,
      'cancelled': 0,
    };

    for (final order in orders) {
      print(
          '📊 OrdersService: Processing order ${order.id} with status: "${order.status}"');
      switch (order.status?.toLowerCase()) {
        case 'confirmed':
          stats['pending'] = (stats['pending'] ?? 0) + 1;
          print('📊 OrdersService: Incremented pending count');
          break;
        case 'shipped':
          stats['in_progress'] = (stats['in_progress'] ?? 0) + 1;
          print('📊 OrdersService: Incremented in_progress count');
          break;
        case 'delivered':
          stats['completed'] = (stats['completed'] ?? 0) + 1;
          print('📊 OrdersService: Incremented completed count');
          break;
        case 'cancelled':
          stats['cancelled'] = (stats['cancelled'] ?? 0) + 1;
          print('📊 OrdersService: Incremented cancelled count');
          break;
        default:
          print('📊 OrdersService: Unknown status: "${order.status}"');
      }
    }

    print('📊 OrdersService: Final stats: $stats');
    return stats;
  }

  /// Handle Dio errors and convert to app exceptions
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
            'Connection timeout. Please check your internet connection.');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Server error occurred';

        switch (statusCode) {
          case 400:
            return Exception('Bad request: $message');
          case 401:
            return Exception('Unauthorized. Please login again.');
          case 403:
            return Exception('Access denied: $message');
          case 404:
            return Exception('Resource not found: $message');
          case 500:
            return Exception('Server error: $message');
          default:
            return Exception('Error $statusCode: $message');
        }

      case DioExceptionType.cancel:
        return Exception('Request was cancelled');

      case DioExceptionType.connectionError:
        return Exception('No internet connection. Please check your network.');

      default:
        return Exception('An unexpected error occurred: ${e.message}');
    }
  }
}
