import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/services/delivery_flow_manager.dart';
import '../../../core/services/order_status_service.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../models/models.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/status_filter_tab.dart';
import 'order_details_screen.dart';

class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _statusTabs = [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(assignedOrdersProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: _statusTabs.map((status) => Tab(text: status)).toList(),
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle:
              AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTypography.labelMedium,
        ),
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(assignedOrdersProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: _statusTabs
            .map((status) => _buildOrdersList(ordersAsync, status))
            .toList(),
      ),
    );
  }

  Widget _buildOrdersList(
      AsyncValue<List<SalesOrder>> ordersAsync, String selectedStatus) {
    return ordersAsync.when(
      data: (orders) {
        final filteredOrders = _filterOrdersByStatus(orders, selectedStatus);

        if (filteredOrders.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(assignedOrdersProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              final order = filteredOrders[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OrderCard(
                  orderNumber: order.soNumber ?? 'Unknown',
                  clientName:
                      order.clientName ?? order.recepientsName ?? 'Unknown',
                  address: order.clientAddress ?? 'No address',
                  status: order.status ?? 'Unknown',
                  items: order.items
                          ?.map((item) => item.productName ?? 'Unknown')
                          .toList() ??
                      [],
                  totalAmount:
                      CurrencyFormatter.formatKES(order.totalAmount ?? 0.0),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailsScreen(
                          orderId: order.id.toString(),
                        ),
                      ),
                    );
                  },
                  onStartDelivery: () async {
                    final success = await DeliveryFlowManager.startDelivery(
                      context,
                      ref,
                      order.id,
                    );

                    if (success) {
                      DeliveryFlowManager.refreshOrderData(ref, order.id);
                    }
                  },
                  onViewDetails: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailsScreen(
                          orderId: order.id.toString(),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load orders',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(assignedOrdersProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  List<SalesOrder> _filterOrdersByStatus(
      List<SalesOrder> orders, String selectedStatus) {
    if (selectedStatus == 'All') return orders;

    return orders.where((order) {
      final orderStatus = OrderStatusService.getDisplayText(order.status ?? '');
      return orderStatus == selectedStatus;
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No orders found',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You don\'t have any orders in this status',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
