import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/application/services/map_service.dart';
import 'package:dual_role_delivery_app/core/utils/mumbai_areas.dart';
import 'package:dual_role_delivery_app/core/widgets/gradient_button.dart';
import 'package:dual_role_delivery_app/core/widgets/role_session_banner.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/features/map/map_route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum OrderSort {
  priority,
  eta,
  distance,
  orderTime,
}

class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedOrderIds = {};
  OrderSort _sort = OrderSort.priority;
  OrderStatus? _statusFilter;
  MumbaiArea? _areaFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(orderControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Active Orders'),
      ),
      floatingActionButton: _selectedOrderIds.length > 1
          ? FloatingActionButton.extended(
              onPressed: () {
                final orders = ordersState.value
                        ?.where((o) => _selectedOrderIds.contains(o.id))
                        .toList() ??
                    [];
                if (orders.isNotEmpty) {
                  ref
                      .read(orderControllerProvider.notifier)
                      .assignBatch(_selectedOrderIds.toList());
                  context.push('/map', extra: MapRouteArgs.batch(orders));
                }
              },
              icon: const Icon(Icons.route),
              label: const Text('View Batch Route'),
            )
          : null,
      body: ordersState.when(
        data: (orders) {
          final filtered = _applyFilters(orders);
          if (filtered.isEmpty) {
            return _buildEmptyState(theme);
          }
          return Column(
            children: [
              if (authState.role == UserRole.manager)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: RoleSessionBanner(),
                ),
              if (authState.role == UserRole.manager)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    children: [
                      GradientButton(
                        onPressed: () => context.push('/orders/new'),
                        label: 'Add Order',
                        icon: Icons.add_circle_outline,
                        colors: const [Color(0xFF7B5CFF), Color(0xFF2D9CFF)],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/orders/history'),
                        icon: const Icon(Icons.history),
                        label: const Text('Order History'),
                      ),
                    ],
                  ),
                ),
              _buildFilters(theme),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final order = filtered[index];
                    final selected = _selectedOrderIds.contains(order.id);
                    final risk = _isSlaRisk(order, settings);
                    final areaLabel = _resolveAreaLabel(order);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: order.status.color,
                          child: Text(
                            order.priorityScore.toStringAsFixed(0),
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(order.foodName),
                        subtitle: Text(
                          'To: ${order.customerName} • ${order.status.label} • $areaLabel${order.assignedDriverName != null ? ' • ${order.assignedDriverName}' : ''}',
                        ),
                        trailing: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (risk)
                              Chip(
                                label: const Text('SLA Risk'),
                                backgroundColor: Colors.red.shade400,
                                labelStyle:
                                    const TextStyle(color: Colors.white),
                              ),
                            Checkbox(
                              value: selected,
                              onChanged: (_) {
                                setState(() {
                                  if (selected) {
                                    _selectedOrderIds.remove(order.id);
                                  } else {
                                    _selectedOrderIds.add(order.id);
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          context.push('/order-details/${order.id}');
                        },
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

  List<Order> _applyFilters(List<Order> orders) {
    final query = _searchController.text.trim().toLowerCase();
    Iterable<Order> filtered = orders;
    if (_statusFilter != null) {
      filtered = filtered.where((order) => order.status == _statusFilter);
    }
    if (_areaFilter != null) {
      filtered =
          filtered.where((order) => _resolveAreaLabel(order) == _areaFilter!.label);
    }
    if (query.isNotEmpty) {
      filtered = filtered.where((order) {
        return order.customerName.toLowerCase().contains(query) ||
            order.foodName.toLowerCase().contains(query) ||
            order.id.toLowerCase().contains(query);
      });
    }
    final list = filtered.toList();
    list.sort((a, b) {
      switch (_sort) {
        case OrderSort.eta:
          return a.eta.inMinutes.compareTo(b.eta.inMinutes);
        case OrderSort.distance:
          return a.distanceInKm.compareTo(b.distanceInKm);
        case OrderSort.orderTime:
          return b.orderTime.compareTo(a.orderTime);
        case OrderSort.priority:
          return b.priorityScore.compareTo(a.priorityScore);
      }
    });
    return list;
  }

  Widget _buildFilters(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search orders, customers, or IDs',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<MumbaiArea?>(
                  key: ValueKey(_areaFilter),
                  initialValue: _areaFilter,
                  decoration: const InputDecoration(
                    labelText: 'Area',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Areas'),
                    ),
                    ...mumbaiAreas.map(
                      (area) => DropdownMenuItem(
                        value: area,
                        child: Text(area.label),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _areaFilter = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              DropdownButton<OrderSort>(
                value: _sort,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _sort = value);
                },
                items: const [
                  DropdownMenuItem(
                      value: OrderSort.priority, child: Text('Priority')),
                  DropdownMenuItem(value: OrderSort.eta, child: Text('ETA')),
                  DropdownMenuItem(
                      value: OrderSort.distance, child: Text('Distance')),
                  DropdownMenuItem(
                      value: OrderSort.orderTime, child: Text('Newest')),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    ...OrderStatus.values.map((status) {
                      return ChoiceChip(
                        label: Text(status.label),
                        selected: _statusFilter == status,
                        onSelected: (_) =>
                            setState(() => _statusFilter = status),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _resolveAreaLabel(Order order) {
    final direct = order.deliveryAddress?.trim();
    if (direct != null && direct.isNotEmpty) {
      final match = mumbaiAreas
          .firstWhere((area) => area.label.toLowerCase() == direct.toLowerCase(),
              orElse: () => const MumbaiArea('Unknown', Location(0, 0)));
      if (match.label != 'Unknown') return match.label;
    }
    final destination = order.destination;
    MumbaiArea closest = mumbaiAreas.first;
    double minDistance = double.infinity;
    for (final area in mumbaiAreas) {
      final dist = MapService.getDistance(destination, area.location);
      if (dist < minDistance) {
        minDistance = dist;
        closest = area;
      }
    }
    return closest.label;
  }

  bool _isSlaRisk(Order order, SettingsState settings) {
    final now = DateTime.now();
    final age = now.difference(order.orderTime);
    final projected = age + order.etaToDropoff;
    return projected.inMinutes >= settings.slaRiskMinutes;
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'No orders match your filters',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search or filter criteria.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
