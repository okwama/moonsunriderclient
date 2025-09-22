import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riders_app/core/theme/app_typography.dart';
import 'package:riders_app/features/auth/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/debug_logger.dart';
import '../../../core/services/order_status_service.dart';
import '../../../models/models.dart';
import '../../orders/providers/orders_provider.dart';
import '../../orders/screens/orders_list_screen.dart';
import '../../orders/screens/order_details_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../widgets/quick_action_button.dart';
import '../widgets/recent_order_card.dart';
import '../widgets/stats_card.dart';
import '../../navigation/navigation_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(assignedOrdersProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              NavigationService.navigateToProfile(context);
            },
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh auth first, then orders
          try {
            await ref.read(authNotifierProvider.notifier).refreshAuth();
          } catch (e) {
            DebugLogger.warning(
                'Auth refresh failed during pull-to-refresh: $e');
          }
          ref.invalidate(assignedOrdersProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(),

              const SizedBox(height: 24),

              // Stats Cards
              _buildStatsSection(ordersAsync),

              const SizedBox(height: 24),

              // Quick Actions
              _buildQuickActionsSection(context),

              const SizedBox(height: 24),

              // Recent Orders
              _buildRecentOrdersSection(ordersAsync, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.delivery_dining,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ready to deliver today?',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(AsyncValue<List<SalesOrder>> ordersAsync) {
    return ordersAsync.when(
      data: (orders) {
        DebugLogger.orders('Building stats for ${orders.length} orders');

        final pendingOrders = orders
            .where((order) => order.status?.toLowerCase() == 'confirmed')
            .length;
        final inProgressOrders = orders
            .where((order) => order.status?.toLowerCase() == 'shipped')
            .length;
        final completedOrders = orders
            .where((order) => order.status?.toLowerCase() == 'delivered')
            .length;

        DebugLogger.orders(
            'Stats - Pending: $pendingOrders, In Progress: $inProgressOrders, Completed: $completedOrders');

        return Column(
          children: [
            // First row: Pending and In Progress
            Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'Pending',
                    value: pendingOrders.toString(),
                    icon: Icons.schedule,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    title: 'In Progress',
                    value: inProgressOrders.toString(),
                    icon: Icons.local_shipping,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Second row: Completed and Total (or another stat)
            Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'Completed',
                    value: completedOrders.toString(),
                    icon: Icons.check_circle,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    title: 'Total',
                    value: (pendingOrders + inProgressOrders + completedOrders)
                        .toString(),
                    icon: Icons.analytics,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: StatsCard(
                      title: 'Pending',
                      value: '...',
                      icon: Icons.schedule,
                      color: AppColors.warning)),
              SizedBox(width: 12),
              Expanded(
                  child: StatsCard(
                      title: 'In Progress',
                      value: '...',
                      icon: Icons.local_shipping,
                      color: AppColors.primary)),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: StatsCard(
                      title: 'Completed',
                      value: '...',
                      icon: Icons.check_circle,
                      color: AppColors.success)),
              SizedBox(width: 12),
              Expanded(
                  child: StatsCard(
                      title: 'Total',
                      value: '...',
                      icon: Icons.analytics,
                      color: AppColors.secondary)),
            ],
          ),
        ],
      ),
      error: (error, stack) => const Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: StatsCard(
                      title: 'Pending',
                      value: '0',
                      icon: Icons.schedule,
                      color: AppColors.warning)),
              SizedBox(width: 12),
              Expanded(
                  child: StatsCard(
                      title: 'In Progress',
                      value: '0',
                      icon: Icons.local_shipping,
                      color: AppColors.primary)),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: StatsCard(
                      title: 'Completed',
                      value: '0',
                      icon: Icons.check_circle,
                      color: AppColors.success)),
              SizedBox(width: 12),
              Expanded(
                  child: StatsCard(
                      title: 'Total',
                      value: '0',
                      icon: Icons.analytics,
                      color: AppColors.secondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                title: 'View Orders',
                icon: Icons.list_alt,
                color: AppColors.primary,
                onTap: () {
                  NavigationService.navigateToOrders(context);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionButton(
                title: 'Start Delivery',
                icon: Icons.play_arrow,
                color: AppColors.success,
                onTap: () {
                  NavigationService.navigateToOrders(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentOrdersSection(
      AsyncValue<List<SalesOrder>> ordersAsync, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Orders',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                NavigationService.navigateToOrders(context);
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ordersAsync.when(
          data: (orders) {
            if (orders.isEmpty) {
              return _buildEmptyState();
            }

            final recentOrders = orders.take(3).toList();
            return Column(
              children: recentOrders.map((order) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RecentOrderCard(
                    orderNumber: order.soNumber ?? 'Unknown',
                    clientName:
                        order.clientName ?? order.recepientsName ?? 'Unknown',
                    address: order.clientAddress ?? 'No address',
                    status: order.status ?? 'Unknown',
                    statusColor:
                        OrderStatusService.getStatusColor(order.status ?? ''),
                    onTap: () {
                      NavigationService.navigateToOrderDetails(
                        context,
                        order.id.toString(),
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => _buildEmptyState(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No orders yet',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll see your assigned orders here',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
