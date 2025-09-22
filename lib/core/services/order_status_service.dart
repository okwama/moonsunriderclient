import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OrderStatusService {
  /// Get display text for order status
  static String getDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Pending';
      case 'shipped':
        return 'In Progress';
      case 'delivered':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  /// Get color for order status
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppColors.warning;
      case 'shipped':
        return AppColors.primary;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Check if delivery can be started
  static bool canStartDelivery(String status) {
    return status.toLowerCase() == 'confirmed';
  }

  /// Check if delivery can be completed
  static bool canCompleteDelivery(String status) {
    return status.toLowerCase() == 'shipped';
  }

  /// Get action button text based on status
  static String getActionButtonText(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Start Delivery';
      case 'shipped':
        return 'Complete Delivery';
      case 'delivered':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'View Details';
    }
  }

  /// Get status chip widget
  static Widget buildStatusChip(String status) {
    final displayText = getDisplayText(status);
    final color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        displayText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Get status text widget with background
  static Widget buildStatusText(String status) {
    final displayText = getDisplayText(status);
    final color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
