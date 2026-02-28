import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/features/map/map_route_args.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Provider to get a single order by its ID
final orderByIdProvider = Provider.family<Order?, String>((ref, orderId) {
  final ordersState = ref.watch(orderControllerProvider);
  return ordersState.when(
    data: (orders) {
      try {
        return orders.firstWhere((order) => order.id == orderId);
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (e, st) => null,
  );
});

class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    final authState = ref.watch(authControllerProvider);
    final theme = Theme.of(context);

    if (order == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.foodName, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('For: ${order.customerName}',
                style: theme.textTheme.titleLarge),
            if (order.customerContact != null) ...[
              const SizedBox(height: 8),
              Text('Contact: ${order.customerContact}',
                  style: theme.textTheme.bodyMedium),
            ],
            if (order.deliveryAddress != null) ...[
              const SizedBox(height: 8),
              Text('Address: ${order.deliveryAddress}',
                  style: theme.textTheme.bodyMedium),
            ],
            if (order.totalAmount != null) ...[
              const SizedBox(height: 8),
              Text('Total: \$${order.totalAmount!.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 8),
            _buildStatusChip(order),
            if (order.batchId != null) ...[
              const SizedBox(height: 8),
              Text('Batch: ${order.batchId}',
                  style: theme.textTheme.bodyMedium),
            ],
            if (order.assignedDriverName != null) ...[
              const SizedBox(height: 8),
              Text('Driver: ${order.assignedDriverName}',
                  style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 24),
            Hero(
              tag: 'order-${order.id}',
              child: Material(
                color: Colors.transparent,
                child: _buildPriorityCard(context, order, theme),
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: const Text('View on Map'),
              subtitle: Text(order.destination.toString()),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  context.push('/map', extra: MapRouteArgs.single(order)),
            ),
            if (authState.role == UserRole.driver &&
                order.status.next != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(orderControllerProvider.notifier)
                        .updateOrderStatus(order.id, order.status.next!);
                  },
                  icon: const Icon(Icons.update),
                  label: Text('Mark as ${order.status.next!.label}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityCard(
      BuildContext context, Order order, ThemeData theme) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Priority Score: ${order.priorityScore.toStringAsFixed(1)}',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Score Breakdown:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildScoreRow(
              'Food Urgency (${order.urgency.name})',
              order.urgency.weight.toStringAsFixed(1),
            ),
            _buildScoreRow(
              'Pickup Distance',
              '${order.driverDistanceKm.toStringAsFixed(1)} km',
            ),
            _buildScoreRow(
              'Customer Rating (${order.customerReview.rating.toStringAsFixed(1)})',
              order.customerReview.weight.toStringAsFixed(1),
            ),
            _buildScoreRow(
              'Dropoff ETA',
              '${order.etaToDropoff.inMinutes} min',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, String valueLabel) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            valueLabel,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(Order order) {
    return Chip(
      avatar: Icon(order.status.icon, size: 18, color: Colors.white),
      backgroundColor: order.status.color,
      label: Text(
        order.status.label,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
