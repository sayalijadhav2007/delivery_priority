import 'dart:async';
import 'dart:math';

import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final driverLocationProvider =
    StateNotifierProvider<DriverLocationController, Location>((ref) {
  return DriverLocationController();
});

class DriverLocationController extends StateNotifier<Location> {
  static const _center = Location(34.0522, -118.2437);
  static const _radius = 0.01;

  Timer? _timer;
  double _angle = 0;
  bool _manualOverride = false;

  DriverLocationController() : super(_center) {
    _startSimulation();
  }

  void _startSimulation() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_manualOverride) {
        return;
      }
      _angle += 0.35;
      final lat = _center.latitude + cos(_angle) * _radius;
      final lon = _center.longitude + sin(_angle) * _radius;
      state = Location(lat, lon);
    });
  }

  void setLocation(Location location) {
    _manualOverride = true;
    state = location;
  }

  void stopManualOverride() {
    _manualOverride = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
