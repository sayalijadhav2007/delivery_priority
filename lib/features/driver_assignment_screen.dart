import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/application/providers/driver_provider.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/driver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DriverAssignmentScreen extends ConsumerWidget {
  const DriverAssignmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(orderControllerProvider);
    final drivers = ref.watch(driverProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Assignments'),
      ),
      body: ordersState.when(
        data: (orders) {
          final unassigned = orders
              .where((order) => order.assignedDriverId == null)
              .toList();
          return Column(
            children: [
              _buildDriverRow(context, orders, drivers),
              const Divider(height: 1),
              Expanded(
                child: unassigned.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.separated(
                        itemCount: unassigned.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final order = unassigned[index];
                          return ListTile(
                            title: Text(order.foodName),
                            subtitle: Text('To: ${order.customerName}'),
                            trailing: PopupMenuButton(
                              icon: const Icon(Icons.person_add_alt_1),
                              onSelected: (driver) {
                                ref
                                    .read(orderControllerProvider.notifier)
                                    .assignDriver(
                                      order.id,
                                      driver.id,
                                      driver.name,
                                    );
                              },
                              itemBuilder: (context) => drivers
                                  .map(
                                    (driver) => PopupMenuItem(
                                      value: driver,
                                      child: Text(driver.name),
                                    ),
                                  )
                                  .toList(),
                            ),
                          );
                        },
                      ),
              ),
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

  Widget _buildDriverRow(
    BuildContext context,
    List<Order> orders,
    List<Driver> drivers,
  ) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        scrollDirection: Axis.horizontal,
        itemCount: drivers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final driver = drivers[index];
          final count = orders
              .where((order) => order.assignedDriverId == driver.id)
              .length;
          return Container(
            width: 160,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(driver.name,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text('$count active orders'),
              ],
            ),
          );
        },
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
            Icon(Icons.assignment_turned_in_outlined,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'All orders assigned',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'New orders will appear here for assignment.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
