import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(orderControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: ordersState.when(
        data: (orders) {
          final delivered = orders
              .where((order) => order.status == OrderStatus.delivered)
              .toList();
          if (delivered.isEmpty) {
            return _buildEmptyState(context);
          }
          final avgEta = delivered
                  .map((order) => order.etaToDropoff.inMinutes)
                  .reduce((a, b) => a + b) /
              delivered.length;
          final avgDistance = delivered
                  .map((order) => order.distanceInKm)
                  .reduce((a, b) => a + b) /
              delivered.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _metric('Delivered', delivered.length.toString()),
                      _metric('Avg ETA', '${avgEta.toStringAsFixed(0)}m'),
                      _metric('Avg KM', avgDistance.toStringAsFixed(1)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...delivered.map((order) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.verified_outlined,
                        color: Colors.green),
                    title: Text(order.foodName),
                    subtitle: Text(
                      'Customer: ${order.customerName} • ETA: ${order.etaToDropoff.inMinutes}m',
                    ),
                    trailing: Text(
                      order.orderTime.toLocal().toString().split('.').first,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                );
              }),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'No delivered orders yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Delivered orders will appear here.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
