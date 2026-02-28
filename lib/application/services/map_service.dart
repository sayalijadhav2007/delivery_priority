import 'dart:math';

import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mapServiceProvider = Provider((ref) => MapService());

class MapService {
  static double getDistance(Location point1, Location point2) {
    const earthRadiusKm = 6371.0;

    final dLat = _degreesToRadians(point2.latitude - point1.latitude);
    final dLon = _degreesToRadians(point2.longitude - point1.longitude);

    final lat1 = _degreesToRadians(point1.latitude);
    final lat2 = _degreesToRadians(point2.latitude);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) * sin(dLon / 2) * cos(lat1) * cos(lat2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Estimates the time of arrival (ETA) based on distance and average speed.
  static Duration calculateEta(
    double distanceKm,
    TrafficLevel traffic, {
    double averageSpeedKmh = 40.0,
  }) {
    final hours = distanceKm / (averageSpeedKmh / traffic.factor);
    final minutes = hours * 60;
    return Duration(minutes: minutes.round());
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180.0);
  }
}
