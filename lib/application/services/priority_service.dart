import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/application/providers/traffic_provider.dart';
import 'package:dual_role_delivery_app/application/services/map_service.dart';
import 'package:dual_role_delivery_app/application/services/route_service.dart';
import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final priorityServiceProvider = Provider((ref) {
  final settings = ref.watch(settingsProvider);
  final routeService = ref.watch(routeServiceProvider);
  final traffic = ref.watch(trafficProvider);
  return PriorityService(settings, routeService, traffic);
});

/// A service responsible for calculating the priority of delivery orders.
class PriorityService {
  final SettingsState _settings;
  final RouteService _routeService;
  final TrafficLevel _traffic;

  PriorityService(this._settings, this._routeService, this._traffic);

  /// Calculates the initial priority score for a list of orders using Haversine distance.
  List<Order> calculateInitialPriorities(
      List<Order> orders, Location driverLocation) {
    for (var order in orders) {
      order.distanceInKm =
          MapService.getDistance(order.pickup, order.destination);
      order.driverDistanceKm =
          MapService.getDistance(driverLocation, order.pickup);
      order.etaToPickup =
          MapService.calculateEta(order.driverDistanceKm, _traffic);
      order.etaToDropoff =
          MapService.calculateEta(order.distanceInKm, _traffic);
      order.eta = order.etaToDropoff;
      order.priorityScore = _calculateScore(order, _traffic, _settings);
    }
    orders.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return orders;
  }

  /// Updates the priority score for a list of orders with road-based distance from OSRM.
  Future<List<Order>> updatePrioritiesWithRoadDistance(
      List<Order> orders, Location driverLocation) async {
    for (var order in orders) {
      final routeData =
          await _routeService.getRoute(order.pickup, order.destination);
      order.distanceInKm = routeData['distance'];
      order.driverDistanceKm =
          MapService.getDistance(driverLocation, order.pickup);
      order.etaToPickup =
          MapService.calculateEta(order.driverDistanceKm, _traffic);
      order.etaToDropoff =
          MapService.calculateEta(order.distanceInKm, _traffic);
      order.eta = order.etaToDropoff;
      order.priorityScore = _calculateScore(order, _traffic, _settings);
    }
    orders.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return orders;
  }

  List<Order> updatePriorities(
    List<Order> orders,
    Location driverLocation,
    TrafficLevel traffic,
    SettingsState settings,
  ) {
    for (final order in orders) {
      order.driverDistanceKm =
          MapService.getDistance(driverLocation, order.pickup);
      order.etaToPickup =
          MapService.calculateEta(order.driverDistanceKm, traffic);
      order.etaToDropoff =
          MapService.calculateEta(order.distanceInKm, traffic);
      order.eta = order.etaToDropoff;
      order.priorityScore = _calculateScore(order, traffic, settings);
    }
    orders.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return orders;
  }

  double _calculateScore(
    Order order,
    TrafficLevel traffic,
    SettingsState settings,
  ) {
    /// --- PRIORITY FORMULA ---
    /// This is the core business logic of the application.
    /// Each parameter is weighted to contribute to a final score.
    final foodUrgencyWeight = order.urgency.weight * settings.urgencyWeight;
    final distanceFactor =
        _calculateDistanceFactor(order.distanceInKm) * settings.distanceWeight;
    final driverDistanceFactor = _calculateDistanceFactor(order.driverDistanceKm) *
        settings.driverDistanceWeight;
    final customerRatingWeight =
        order.customerReview.weight * settings.ratingWeight;
    final trafficFactor = traffic.factor * settings.trafficWeight;

    // The final score is a sum of all weighted factors.
    // This model is simple and can be easily extended with more parameters
    // like order age, traffic conditions, or order value.
    final totalScore = foodUrgencyWeight +
        distanceFactor +
        driverDistanceFactor +
        customerRatingWeight -
        trafficFactor;

    return totalScore;
  }

  /// Calculates a distance factor. Closer orders get a higher score.
  double _calculateDistanceFactor(double distanceInKm) {
    // This is a simple linear scaling. For a real-world app, you might use
    // a non-linear function or consult a logistics expert.
    if (distanceInKm < 2) return 20; // Very close
    if (distanceInKm < 5) return 10; // Nearby
    if (distanceInKm < 10) return 5; // Mid-range
    return 0; // Far away
  }
}
