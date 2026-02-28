import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SlaMonitoringScreen extends ConsumerWidget {
  const SlaMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(orderControllerProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SLA Monitoring'),
      ),
      body: ordersState.when(
        data: (orders) {
          final now = DateTime.now();
          final active = orders
              .where((order) => order.status != OrderStatus.delivered)
              .toList();
          active.sort((a, b) {
            final aProjected = now.difference(a.orderTime) + a.etaToDropoff;
            final bProjected = now.difference(b.orderTime) + b.etaToDropoff;
            return bProjected.compareTo(aProjected);
          });

          if (active.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            itemCount: active.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final order = active[index];
              final age = now.difference(order.orderTime);
              final projected = age + order.etaToDropoff;
              final risk = projected.inMinutes >= settings.slaRiskMinutes;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: risk
                      ? Colors.red.shade400
                      : Colors.green.shade400,
                  child: Text(
                    order.id.split('-').last,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(order.foodName),
                subtitle: Text(
                  'Age: ${age.inMinutes}m • ETA: ${order.etaToDropoff.inMinutes}m',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${projected.inMinutes}m total',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: risk ? Colors.red : Colors.green,
                      ),
                    ),
                    Text(risk ? 'Risk' : 'On Track',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer_off_outlined,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'No active SLAs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'All orders are delivered or none are active.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
