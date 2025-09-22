import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/pickup_confirmation_dialog.dart';
import '../widgets/delivery_loading_widget.dart';
import '../../features/orders/services/orders_service.dart';
import '../../features/orders/providers/orders_provider.dart';
import '../../features/orders/screens/delivery_completion_screen.dart';
import '../../models/models.dart';
import 'order_status_service.dart';

class DeliveryFlowManager {
  /// Start delivery with consistent flow
  static Future<bool> startDelivery(
    BuildContext context,
    WidgetRef ref,
    int orderId, {
    String? customMessage,
  }) async {
    try {
      // Show pickup confirmation dialog
      final confirmed = await PickupConfirmationDialog.show(
        context,
        additionalInfo: customMessage ??
            '• Verify all items are available\n• Check order details\n• Confirm pickup location',
      );

      if (!confirmed) return false;

      // Show loading state
      DeliveryLoadingWidget.show(context, 'Starting delivery...');

      // Call the API to start delivery
      final ordersService = ref.read(ordersServiceProvider);
      await ordersService.startDelivery(orderId);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery started successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }

      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start delivery: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  /// Complete delivery with consistent flow
  static Future<bool> completeDelivery(
    BuildContext context,
    WidgetRef ref,
    int orderId,
    SalesOrder order,
  ) async {
    try {
      // Navigate to delivery completion page
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DeliveryCompletionScreen(
            orderId: orderId.toString(),
            order: order,
          ),
        ),
      );

      return result == true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to complete delivery: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  /// Refresh order data consistently
  static void refreshOrderData(WidgetRef ref, int orderId) {
    ref.invalidate(orderByIdProvider(orderId));
    ref.invalidate(assignedOrdersProvider);
  }

  /// Check if order can be acted upon
  static bool canStartDelivery(String status) {
    return OrderStatusService.canStartDelivery(status);
  }

  static bool canCompleteDelivery(String status) {
    return OrderStatusService.canCompleteDelivery(status);
  }

  /// Get action button text
  static String getActionButtonText(String status) {
    return OrderStatusService.getActionButtonText(status);
  }
}
