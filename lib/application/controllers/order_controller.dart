import 'dart:async';

import 'package:dual_role_delivery_app/application/providers/driver_location_provider.dart';
import 'package:dual_role_delivery_app/application/providers/notification_provider.dart';
import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/application/providers/traffic_provider.dart';
import 'package:dual_role_delivery_app/application/services/priority_service.dart';
import 'package:dual_role_delivery_app/data/repositories/order_repository_impl.dart';
import 'package:dual_role_delivery_app/domain/models/app_notification.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/domain/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Provider for the repository implementation
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return createOrderRepository();
  // In a real app, you could switch this out based on environment:
  // if (kReleaseMode) {
  //   return ApiOrderRepository();
  // } else {
  //   return MockOrderRepository();
  // }
});

// 2. The State Notifier Controller
final orderControllerProvider =
    StateNotifierProvider.autoDispose<OrderController, AsyncValue<List<Order>>>(
        (ref) {
  ref.keepAlive();
  return OrderController(
    ref.watch(orderRepositoryProvider),
    ref.watch(priorityServiceProvider),
    ref,
  );
});

class OrderController extends StateNotifier<AsyncValue<List<Order>>> {
  final OrderRepository _repository;
  final PriorityService _priorityService;
  final Ref _ref;
  Timer? _liveTimer;

  OrderController(this._repository, this._priorityService, this._ref)
      : super(const AsyncValue.loading()) {
    fetchAndPrioritizeOrders();
    _startLiveUpdates();
  }

  Future<void> fetchAndPrioritizeOrders() async {
    state = const AsyncValue.loading();
    try {
      // 1. Fetch orders
      final orders = await _repository.getOrders();
      if (!mounted) return;

      // 2. Calculate initial priorities (synchronously) and update UI
      final driverLocation = _ref.read(driverLocationProvider);
      final initialPrioritizedOrders =
          _priorityService.calculateInitialPriorities(orders, driverLocation);
      state = AsyncValue.data(initialPrioritizedOrders);

      // 3. Update priorities with road distance in the background
      final updatedPrioritizedOrders = await _priorityService
          .updatePrioritiesWithRoadDistance(orders, driverLocation);
      if (!mounted) return;
      await _repository.saveOrders(updatedPrioritizedOrders);
      state = AsyncValue.data(updatedPrioritizedOrders);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refreshOrders() async {
    await fetchAndPrioritizeOrders();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final current = state.value ?? [];
    final updated = current
        .map((order) =>
            order.id == orderId ? order.copyWith(status: status) : order)
        .toList();
    state = AsyncValue.data(updated);
    final target = updated.firstWhere((order) => order.id == orderId);
    await _repository.updateOrder(target);
    _ref
        .read(notificationProvider.notifier)
        .addStatusUpdate(target, status);
  }

  Future<String> assignBatch(List<String> orderIds) async {
    final batchId = 'BATCH-${DateTime.now().millisecondsSinceEpoch}';
    final current = state.value ?? [];
    final updated = current
        .map((order) => orderIds.contains(order.id)
            ? order.copyWith(batchId: batchId)
            : order)
        .toList();
    state = AsyncValue.data(updated);
    await _repository.saveOrders(updated);
    return batchId;
  }

  Future<void> assignDriver(String orderId, String driverId, String driverName) async {
    final current = state.value ?? [];
    final updated = current
        .map((order) => order.id == orderId
            ? order.copyWith(
                assignedDriverId: driverId,
                assignedDriverName: driverName,
              )
            : order)
        .toList();
    state = AsyncValue.data(updated);
    final target = updated.firstWhere((order) => order.id == orderId);
    await _repository.updateOrder(target);
    _ref.read(notificationProvider.notifier).add(AppNotification(
          id: '$orderId-assign-${DateTime.now().millisecondsSinceEpoch}',
          title: 'Order $orderId assigned',
          message: 'Assigned to $driverName.',
          type: NotificationType.system,
          createdAt: DateTime.now(),
        ));
  }

  Future<void> addOrder(Order order) async {
    final current = state.value ?? await _repository.getOrders();
    final updated = [...current, order];
    final driverLocation = _ref.read(driverLocationProvider);
    final initial =
        _priorityService.calculateInitialPriorities(updated, driverLocation);
    state = AsyncValue.data(initial);
    final updatedPrioritized =
        await _priorityService.updatePrioritiesWithRoadDistance(
      initial,
      driverLocation,
    );
    if (!mounted) return;
    await _repository.saveOrders(updatedPrioritized);
    state = AsyncValue.data(updatedPrioritized);
  }

  void _startLiveUpdates() {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final current = state.value;
      if (current == null || current.isEmpty) return;
      final driverLocation = _ref.read(driverLocationProvider);
      final traffic = _ref.read(trafficProvider);
      final settings = _ref.read(settingsProvider);

      final updated = _priorityService.updatePriorities(
        current,
        driverLocation,
        traffic,
        settings,
      );
      state = AsyncValue.data(updated);
      await _repository.saveOrders(updated);
      _ref
          .read(notificationProvider.notifier)
          .evaluatePriorityChanges(updated, settings);
      _ref
          .read(notificationProvider.notifier)
          .evaluateSlaRisk(updated, settings);
    });
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }
}
