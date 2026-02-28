import 'dart:async';

import 'package:dual_role_delivery_app/application/providers/driver_location_provider.dart';
import 'package:dual_role_delivery_app/application/services/route_service.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:dual_role_delivery_app/application/providers/traffic_provider.dart';
import 'package:dual_role_delivery_app/features/map/map_route_args.dart';

class MapScreen extends ConsumerStatefulWidget {
  final MapRouteArgs args;

  const MapScreen({super.key, required this.args});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late List<Order> _orders;
  late LatLng _initialCenter;
  late List<Location> _stops;
  LatLng? _driverPosition;
  List<LatLng> _routePoints = [];
  bool _isLoading = true;
  bool _hasError = false;
  double _routeDistance = 0.0;
  double _routeDuration = 0.0;

  Timer? _timer;
  int _routeIndex = 0;

  @override
  void initState() {
    super.initState();
    _orders = widget.args.orders;
    final first = _orders.first;
    _initialCenter = LatLng(first.pickup.latitude, first.pickup.longitude);
    _stops = _buildStops(_orders);
    _driverPosition = _initialCenter;
    _getRoute();
  }

  List<Location> _buildStops(List<Order> orders) {
    final stops = <Location>[];
    for (final order in orders) {
      stops.add(order.pickup);
      stops.add(order.destination);
    }
    return stops;
  }

  void _getRoute() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final routeService = ref.read(routeServiceProvider);
      final route = _stops.length > 2
          ? await routeService.getRouteMulti(_stops)
          : await routeService.getRoute(
              _stops.first,
              _stops.last,
            );
      setState(() {
        _routePoints = route['points'];
        _routeDistance = route['distance'];
        _routeDuration = route['duration'];
        if (_routePoints.isEmpty) {
          _hasError = true;
        }
      });
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startSimulation() {
    ref.read(driverLocationProvider.notifier).stopManualOverride();
    _timer?.cancel();
    _routeIndex = 0;
    ref.read(driverLocationProvider.notifier).setLocation(
          Location(_routePoints.first.latitude, _routePoints.first.longitude),
        );
    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (_routeIndex >= _routePoints.length - 1) {
        timer.cancel();
        ref.read(driverLocationProvider.notifier).stopManualOverride();
        return;
      }
      setState(() {
        _routeIndex++;
        _driverPosition = _routePoints[_routeIndex];
      });
      ref.read(driverLocationProvider.notifier).setLocation(
            Location(
              _driverPosition!.latitude,
              _driverPosition!.longitude,
            ),
          );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trafficLevel = ref.watch(trafficProvider);
    final liveDriver = ref.watch(driverLocationProvider);
    final authState = ref.watch(authControllerProvider);
    final ordersState = ref.watch(orderControllerProvider);
    final activeOrder =
        widget.args.isBatch ? null : _currentOrder(ordersState);

    Widget body;
    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_hasError) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Failed to load map and route.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _getRoute,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else {
      final markers = <Marker>[];
      for (var i = 0; i < _orders.length; i++) {
        final order = _orders[i];
        markers.add(
          Marker(
            width: 80,
            height: 80,
            point: LatLng(order.pickup.latitude, order.pickup.longitude),
            child: _stopMarker(
              label: 'P${i + 1}',
              icon: Icons.store,
              color: Colors.red,
            ),
          ),
        );
        markers.add(
          Marker(
            width: 80,
            height: 80,
            point: LatLng(order.destination.latitude, order.destination.longitude),
            child: _stopMarker(
              label: 'D${i + 1}',
              icon: Icons.person_pin,
              color: Colors.blue,
            ),
          ),
        );
      }
      body = FlutterMap(
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: 12,
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'dual_role_delivery_app',
            retinaMode: true,
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routePoints,
                strokeWidth: 4.0,
                color: Colors.blue,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              ...markers,
              Marker(
                width: 80.0,
                height: 80.0,
                point: LatLng(liveDriver.latitude, liveDriver.longitude),
                child: const Icon(Icons.delivery_dining,
                    color: Colors.green, size: 40),
              ),
              if (_driverPosition != null)
                Marker(
                  width: 60.0,
                  height: 60.0,
                  point: _driverPosition!,
                  child: const Icon(Icons.directions_walk,
                      color: Colors.teal, size: 30),
                ),
            ],
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.args.isBatch
            ? 'Batch Route (${_orders.length} stops)'
            : 'Order ${_orders.first.id}'),
      ),
      body: Stack(
        children: [
          body,
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Hero(
              tag: widget.args.isBatch
                  ? 'batch-route'
                  : 'order-${_orders.first.id}',
              child: Material(
                color: Colors.transparent,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Route Details',
                            style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 10),
                        Text(
                            'Distance: ${_routeDistance.toStringAsFixed(2)} km'),
                        Text(
                            'ETA: ${_routeDuration.toStringAsFixed(0)} minutes'),
                        Text('Traffic: ${trafficLevel.name}'),
                        const SizedBox(height: 10),
                        if (authState.role == UserRole.driver &&
                            activeOrder != null &&
                            !widget.args.isBatch)
                          _buildDriverFlow(context, activeOrder)
                        else
                          ElevatedButton(
                            onPressed: _startSimulation,
                            child: const Text('Simulate Drive'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Order? _currentOrder(AsyncValue<List<Order>> ordersState) {
    return ordersState.when(
      data: (orders) {
        try {
          return orders.firstWhere((o) => o.id == _orders.first.id);
        } catch (_) {
          return _orders.isNotEmpty ? _orders.first : null;
        }
      },
      loading: () => _orders.isNotEmpty ? _orders.first : null,
      error: (_, __) => _orders.isNotEmpty ? _orders.first : null,
    );
  }

  Widget _buildDriverFlow(BuildContext context, Order order) {
    final next = order.status.next;
    return Column(
      children: [
        const SizedBox(height: 4),
        _buildStatusSteps(order.status),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: next == null
                ? null
                : () {
                    ref
                        .read(orderControllerProvider.notifier)
                        .updateOrderStatus(order.id, next);
                  },
            icon: const Icon(Icons.check_circle_outline),
            label: Text(
              next == null ? 'Delivered' : 'Mark as ${next.label}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSteps(OrderStatus status) {
    final steps = [
      OrderStatus.assigned,
      OrderStatus.pickedUp,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: steps.map((step) {
        final isActive = status.index >= step.index;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? step.color : Colors.grey.shade800,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                step.label,
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _stopMarker({
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: 1),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
