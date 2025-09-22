import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/orders_service.dart';
import '../../../models/models.dart';
import '../../auth/providers/auth_provider.dart';

// Provider for OrdersService
final ordersServiceProvider = Provider<OrdersService>((ref) {
  final apiClient = ref.read(authenticatedApiClientProvider);
  return OrdersService(apiClient);
});

// Provider for assigned orders
final assignedOrdersProvider = FutureProvider<List<SalesOrder>>((ref) async {
  print('🔄 OrdersProvider: Fetching assigned orders...');
  final ordersService = ref.read(ordersServiceProvider);
  final orders = await ordersService.getAssignedOrders();
  print('🔄 OrdersProvider: Fetched ${orders.length} orders');
  for (int i = 0; i < orders.length; i++) {
    final order = orders[i];
    print(
        '🔄 OrdersProvider: Order ${i + 1} - ID: ${order.id}, Status: "${order.status}", SO Number: ${order.soNumber}');
  }
  return orders;
});

// Provider for order by ID
final orderByIdProvider =
    FutureProvider.family<SalesOrder, int>((ref, orderId) async {
  final ordersService = ref.read(ordersServiceProvider);
  return await ordersService.getOrderById(orderId);
});

// Provider for delivery history
final deliveryHistoryProvider = FutureProvider<List<SalesOrder>>((ref) async {
  final ordersService = ref.read(ordersServiceProvider);
  return await ordersService.getDeliveryHistory();
});

// Provider for order statistics
final orderStatisticsProvider = Provider<Map<String, int>>((ref) {
  final ordersAsync = ref.watch(assignedOrdersProvider);

  return ordersAsync.when(
    data: (orders) {
      final ordersService = ref.read(ordersServiceProvider);
      return ordersService.getOrderStatistics(orders);
    },
    loading: () => {
      'total': 0,
      'pending': 0,
      'in_progress': 0,
      'completed': 0,
      'cancelled': 0,
    },
    error: (error, stack) => {
      'total': 0,
      'pending': 0,
      'in_progress': 0,
      'completed': 0,
      'cancelled': 0,
    },
  );
});

// Provider for filtered orders by status
final filteredOrdersProvider =
    Provider.family<List<SalesOrder>, String>((ref, status) {
  final ordersAsync = ref.watch(assignedOrdersProvider);

  return ordersAsync.when(
    data: (orders) {
      final ordersService = ref.read(ordersServiceProvider);
      return ordersService.filterOrdersByStatus(orders, status);
    },
    loading: () => [],
    error: (error, stack) => [],
  );
});

// Provider for searched orders
final searchedOrdersProvider =
    Provider.family<List<SalesOrder>, String>((ref, query) {
  final ordersAsync = ref.watch(assignedOrdersProvider);

  return ordersAsync.when(
    data: (orders) {
      final ordersService = ref.read(ordersServiceProvider);
      return ordersService.searchOrders(orders, query);
    },
    loading: () => [],
    error: (error, stack) => [],
  );
});

// Notifier for managing order operations
class OrdersNotifier extends StateNotifier<AsyncValue<List<SalesOrder>>> {
  final OrdersService _ordersService;

  OrdersNotifier(this._ordersService) : super(const AsyncValue.loading());

  Future<void> loadAssignedOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _ordersService.getAssignedOrders();
      state = AsyncValue.data(orders);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  Future<void> updateOrderStatus(
    int orderId,
    UpdateOrderStatusRequest request,
  ) async {
    try {
      final updatedOrder =
          await _ordersService.updateOrderStatus(orderId, request);

      // Update the order in the current state
      state.whenData((orders) {
        final updatedOrders = orders.map((order) {
          return order.id == orderId ? updatedOrder : order;
        }).toList();
        state = AsyncValue.data(updatedOrders);
      });
    } catch (error, stack) {
      // Handle error - could show a snackbar or dialog
      rethrow;
    }
  }

  Future<void> startDelivery(int orderId) async {
    try {
      final updatedOrder = await _ordersService.startDelivery(orderId);

      // Update the order in the current state
      state.whenData((orders) {
        final updatedOrders = orders.map((order) {
          return order.id == orderId ? updatedOrder : order;
        }).toList();
        state = AsyncValue.data(updatedOrders);
      });
    } catch (error, stack) {
      rethrow;
    }
  }

  Future<void> completeDelivery(
    int orderId,
    CompleteDeliveryRequest request,
  ) async {
    try {
      final updatedOrder =
          await _ordersService.completeDelivery(orderId, request);

      // Update the order in the current state
      state.whenData((orders) {
        final updatedOrders = orders.map((order) {
          return order.id == orderId ? updatedOrder : order;
        }).toList();
        state = AsyncValue.data(updatedOrders);
      });
    } catch (error, stack) {
      rethrow;
    }
  }

  void refresh() {
    loadAssignedOrders();
  }
}

// Provider for OrdersNotifier
final ordersNotifierProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<SalesOrder>>>((ref) {
  final ordersService = ref.read(ordersServiceProvider);
  return OrdersNotifier(ordersService);
});
