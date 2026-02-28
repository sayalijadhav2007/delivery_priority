import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/application/providers/traffic_provider.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_mode.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/core/widgets/gradient_button.dart';
import 'package:dual_role_delivery_app/core/widgets/role_session_banner.dart';
import 'package:dual_role_delivery_app/features/priority_dashboard/widgets/order_card.dart';
import 'package:dual_role_delivery_app/features/map/map_route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PriorityDashboardScreen extends ConsumerStatefulWidget {
  const PriorityDashboardScreen({super.key});

  @override
  ConsumerState<PriorityDashboardScreen> createState() =>
      _PriorityDashboardScreenState();
}

class _PriorityDashboardScreenState
    extends ConsumerState<PriorityDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordersState = ref.watch(orderControllerProvider);
    final trafficLevel = ref.watch(trafficProvider);
    final settings = ref.watch(settingsProvider);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(authState.role == UserRole.driver
            ? 'Delivery Dashboard'
            : 'Priority Delivery Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
          if (authState.role == UserRole.manager)
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => GoRouter.of(context).push('/notifications'),
            ),
          if (authState.role == UserRole.manager)
            IconButton(
              icon: const Icon(Icons.assignment_ind_outlined),
              onPressed: () => GoRouter.of(context).push('/assignments'),
            ),
          if (authState.role == UserRole.manager)
            IconButton(
              icon: const Icon(Icons.timer_outlined),
              onPressed: () => GoRouter.of(context).push('/sla'),
            ),
          if (authState.role == UserRole.manager)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => GoRouter.of(context).push('/settings'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(orderControllerProvider.notifier).refreshOrders();
        },
        label: const Text('Generate & Prioritize'),
        icon: const Icon(Icons.refresh),
      ),
      body: Column(
        children: [
          if (authState.role == UserRole.manager)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: RoleSessionBanner(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logged in as ${authState.role == UserRole.driver ? 'Delivery Man' : 'Manager'}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (authState.role == UserRole.manager)
                      GradientButton(
                        onPressed: () => context.push('/orders/new'),
                        label: 'Add Order',
                        icon: Icons.add_circle_outline,
                        colors: const [
                          Color(0xFFFF4DA6),
                          Color(0xFF2D9CFF)
                        ],
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).logout();
                        if (context.mounted) {
                          context.go('/login');
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (settings.trafficMode == TrafficMode.manual)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SegmentedButton<TrafficLevel>(
                segments: const [
                  ButtonSegment(value: TrafficLevel.low, label: Text('Low')),
                  ButtonSegment(
                      value: TrafficLevel.medium, label: Text('Medium')),
                  ButtonSegment(value: TrafficLevel.high, label: Text('High')),
                ],
                selected: {trafficLevel},
                onSelectionChanged: (newSelection) {
                  ref
                      .read(trafficProvider.notifier)
                      .setManualLevel(newSelection.first);
                  ref.read(orderControllerProvider.notifier).refreshOrders();
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Traffic auto mode: ${trafficLevel.name} (based on time)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          Expanded(
            child: ordersState.when(
              data: (orders) {
                final visible = _filterForRole(orders, authState.role);
                if (visible.isEmpty) {
                  return _buildEmptyState(context);
                }
                return ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final order = visible[index];
                    return InkWell(
                      onTap: () {
                        GoRouter.of(context).push(
                          '/map',
                          extra: MapRouteArgs.single(order),
                        );
                      },
                      child: OrderCard(
                        order: order,
                        isTopPriority: index == 0,
                        isSlaRisk: _isSlaRisk(order, settings),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Failed to load orders:\n$error'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Order> _filterForRole(List<Order> orders, UserRole role) {
    if (role == UserRole.manager) {
      return orders;
    }
    return orders
        .where((order) => order.status != OrderStatus.delivered)
        .toList();
  }

  bool _isSlaRisk(Order order, SettingsState settings) {
    final now = DateTime.now();
    final age = now.difference(order.orderTime);
    final projected = age + order.etaToDropoff;
    return projected.inMinutes >= settings.slaRiskMinutes;
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'No active orders right now',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Generate a new batch or adjust filters.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
