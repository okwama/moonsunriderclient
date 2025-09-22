# Models Documentation

This directory contains all the data models for the Riders App, designed to match the server-side entities and provide type-safe data handling.

## Core Models

### Rider
Represents a delivery rider with authentication and device information.

```dart
final rider = Rider(
  id: 1,
  name: 'John Doe',
  contact: '+1234567890',
  idNumber: 'ID123456',
  companyId: 1,
  company: 'Delivery Co',
  status: 1,
  deviceId: 'device_123',
  deviceName: 'iPhone 12',
);
```

### Client
Represents a customer/client who places orders.

```dart
final client = Client(
  id: 1,
  name: 'Sarah Johnson',
  contact: '+1234567890',
  address: '123 Main St',
  latitude: 40.7128,
  longitude: -74.0060,
  regionId: 1,
  region: 'Downtown',
);
```

### Product
Represents products that can be ordered.

```dart
final product = Product(
  id: 1,
  name: 'Product Name',
  categoryId: 1,
  category: 'Electronics',
  unitCost: 99.99,
  description: 'Product description',
  currentStock: 50,
);
```

### SalesOrder
Represents a sales order with delivery information.

```dart
final order = SalesOrder(
  id: 1,
  soNumber: 'SO-001',
  clientId: 1,
  orderDate: DateTime.now(),
  subtotal: 100.00,
  taxAmount: 16.00,
  totalAmount: 116.00,
  netPrice: 100.00,
  status: 'confirmed',
  myStatus: 1,
  receivedBy: 1,
);
```

### SalesOrderItem
Represents individual items within a sales order.

```dart
final orderItem = SalesOrderItem(
  id: 1,
  salesOrderId: 1,
  productId: 1,
  quantity: 2,
  unitPrice: 50.00,
  taxAmount: 16.00,
  totalPrice: 116.00,
  taxType: '16%',
  netPrice: 100.00,
  shippedQuantity: 0,
);
```

## Authentication Models

### LoginRequest
Used for rider authentication.

```dart
final loginRequest = LoginRequest(
  contact: '+1234567890',
  password: 'password123',
);
```

### LoginResponse
Response from successful authentication.

```dart
final loginResponse = LoginResponse(
  accessToken: 'jwt_token_here',
  refreshToken: 'refresh_token_here',
  rider: rider,
  tokenType: 'Bearer',
  expiresIn: 3600,
);
```

## Delivery Models

### UpdateOrderStatusRequest
Used to update order status.

```dart
final statusRequest = UpdateOrderStatusRequest(
  status: 'shipped',
  notes: 'Order picked up for delivery',
);
```

### CompleteDeliveryRequest
Used when completing a delivery.

```dart
final completeRequest = CompleteDeliveryRequest(
  signature: 'base64_signature_data',
  notes: 'Delivered successfully',
  receivedBy: 1,
);
```

### DeliveryLocation
Represents GPS coordinates for delivery tracking.

```dart
final location = DeliveryLocation(
  latitude: 40.7128,
  longitude: -74.0060,
  address: '123 Main St, Downtown',
  timestamp: DateTime.now(),
);
```

## API Models

### ApiResponse<T>
Generic API response wrapper.

```dart
final apiResponse = ApiResponse<SalesOrder>(
  success: true,
  message: 'Order retrieved successfully',
  data: order,
  errors: null,
);
```

### PaginatedResponse<T>
For paginated API responses.

```dart
final paginatedResponse = PaginatedResponse<SalesOrder>(
  data: [order1, order2, order3],
  total: 100,
  page: 1,
  limit: 10,
  hasNext: true,
  hasPrev: false,
);
```

### PaginationParams
For requesting paginated data.

```dart
final paginationParams = PaginationParams(
  page: 1,
  limit: 10,
  sortBy: 'created_at',
  sortOrder: 'desc',
  search: 'search_term',
);
```

## Usage Examples

### Creating Models from JSON
```dart
// From API response
final orderJson = await apiClient.getOrderById(1);
final order = SalesOrder.fromJson(orderJson);

// From list response
final ordersJson = await apiClient.getAssignedOrders();
final orders = (ordersJson as List)
    .map((json) => SalesOrder.fromJson(json))
    .toList();
```

### Converting Models to JSON
```dart
// For API requests
final requestJson = loginRequest.toJson();
await apiClient.login(requestJson);

// For storage
final orderJson = order.toJson();
await storage.save('order_$id', orderJson);
```

### Using with Riverpod
```dart
// In a provider
final ordersProvider = FutureProvider<List<SalesOrder>>((ref) async {
  final apiClient = ref.read(apiClientProvider);
  final response = await apiClient.getAssignedOrders();
  return (response as List)
      .map((json) => SalesOrder.fromJson(json))
      .toList();
});

// In a widget
class OrdersWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    
    return ordersAsync.when(
      data: (orders) => ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return OrderCard(order: order);
        },
      ),
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

### Order Status Management
```dart
// Check order status
if (order.canStartDelivery) {
  // Show start delivery button
}

if (order.canCompleteDelivery) {
  // Show complete delivery button
}

// Get status enum
final status = order.orderStatus;
switch (status) {
  case OrderStatus.confirmed:
    // Handle confirmed status
    break;
  case OrderStatus.shipped:
    // Handle shipped status
    break;
  case OrderStatus.delivered:
    // Handle delivered status
    break;
}
```

### Filtering and Searching
```dart
final ordersService = OrdersService(apiClient);

// Filter by status
final pendingOrders = ordersService.filterOrdersByStatus(orders, 'confirmed');

// Search orders
final searchResults = ordersService.searchOrders(orders, 'John');

// Get statistics
final stats = ordersService.getOrderStatistics(orders);
print('Total orders: ${stats['total']}');
print('Pending: ${stats['pending']}');
```

## Best Practices

1. **Always use the models** instead of raw JSON maps for type safety
2. **Use the copyWith method** to create modified instances
3. **Handle null values** appropriately in your UI
4. **Use the provided getters** for common checks (e.g., `order.canStartDelivery`)
5. **Follow the enum patterns** for status management
6. **Use the service classes** for business logic operations
7. **Implement proper error handling** when working with API responses

## Generated Files

The `.g.dart` files are automatically generated by the `json_serializable` package. To regenerate them:

```bash
flutter packages pub run build_runner build
```

Or for continuous generation during development:

```bash
flutter packages pub run build_runner watch
```
