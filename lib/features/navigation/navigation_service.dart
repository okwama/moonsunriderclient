import 'package:flutter/material.dart';
import '../orders/screens/order_details_screen.dart';
import '../orders/screens/delivery_screen.dart';

class NavigationService {
  static void navigateToOrderDetails(BuildContext context, String orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(orderId: orderId),
      ),
    );
  }

  static void navigateToDelivery(BuildContext context, String orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeliveryScreen(orderId: orderId),
      ),
    );
  }

  static void navigateToProfile(BuildContext context) {
    // Profile is handled by bottom navigation, so we don't need to navigate
    // This method is kept for consistency
  }

  static void navigateToOrders(BuildContext context) {
    // Orders is handled by bottom navigation, so we don't need to navigate
    // This method is kept for consistency
  }
}
