import 'package:dual_role_delivery_app/domain/models/app_notification.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationProvider =
    StateNotifierProvider<NotificationController, List<AppNotification>>((ref) {
  return NotificationController();
});

class NotificationController extends StateNotifier<List<AppNotification>> {
  NotificationController() : super(const []);

  final Map<String, double> _lastScores = {};
  final Set<String> _slaNotified = {};

  void add(AppNotification notification) {
    state = [notification, ...state];
  }

  void addStatusUpdate(Order order, OrderStatus status) {
    add(AppNotification(
      id: '${order.id}-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Order ${order.id} status updated',
      message: 'Marked as ${status.label} for ${order.customerName}.',
      type: NotificationType.statusUpdate,
      createdAt: DateTime.now(),
    ));
  }

  void evaluatePriorityChanges(List<Order> orders, SettingsState settings) {
    for (final order in orders) {
      final previous = _lastScores[order.id];
      if (previous != null) {
        final delta = (order.priorityScore - previous).abs();
        if (delta >= settings.priorityChangeThreshold) {
          add(AppNotification(
            id: '${order.id}-priority-${DateTime.now().millisecondsSinceEpoch}',
            title: 'Priority changed for ${order.id}',
            message:
                'Priority shifted by ${delta.toStringAsFixed(1)} for ${order.customerName}.',
            type: NotificationType.priorityChange,
            createdAt: DateTime.now(),
          ));
        }
      }
      _lastScores[order.id] = order.priorityScore;
    }
  }

  void evaluateSlaRisk(List<Order> orders, SettingsState settings) {
    final now = DateTime.now();
    for (final order in orders) {
      if (order.status == OrderStatus.delivered) continue;
      final age = now.difference(order.orderTime);
      final projected = age + order.etaToDropoff;
      if (projected.inMinutes >= settings.slaRiskMinutes &&
          !_slaNotified.contains(order.id)) {
        _slaNotified.add(order.id);
        add(AppNotification(
          id: '${order.id}-sla-${DateTime.now().millisecondsSinceEpoch}',
          title: 'SLA risk for ${order.id}',
          message:
              'Projected ${projected.inMinutes} min since order. Consider prioritizing.',
          type: NotificationType.slaRisk,
          createdAt: DateTime.now(),
        ));
      }
    }
  }

  void markAllRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }
}
