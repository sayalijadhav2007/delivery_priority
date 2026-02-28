import 'dart:convert';

import 'package:dual_role_delivery_app/application/services/map_service.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

final routeServiceProvider = Provider((ref) => RouteService());

class RouteService {
  final Map<String, Map<String, dynamic>> _cache = {};
  bool _cacheLoaded = false;

  RouteService() {
    _loadCache();
  }

  Future<void> _loadCache() async {
    if (_cacheLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('route_cache');
    if (raw == null || raw.isEmpty) return;
    final decoded = json.decode(raw) as Map<String, dynamic>;
    decoded.forEach((key, value) {
      _cache[key] = {
        'points': (value['points'] as List<dynamic>)
            .map((p) => LatLng((p['lat'] as num).toDouble(),
                (p['lon'] as num).toDouble()))
            .toList(),
        'distance': (value['distance'] as num).toDouble(),
        'duration': (value['duration'] as num).toDouble(),
      };
    });
    _cacheLoaded = true;
  }

  Future<void> _persistCache() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _cache.map((key, value) {
      return MapEntry(key, {
        'points': (value['points'] as List<LatLng>)
            .map((p) => {'lat': p.latitude, 'lon': p.longitude})
            .toList(),
        'distance': value['distance'],
        'duration': value['duration'],
      });
    });
    await prefs.setString('route_cache', json.encode(payload));
  }

  Future<Map<String, dynamic>> getRoute(
      Location point1, Location point2) async {
    await _loadCache();
    final cacheKey =
        '${point1.latitude},${point1.longitude};${point2.latitude},${point2.longitude}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    try {
      final url =
          'https://router.project-osrm.org/route/v1/driving/${point1.longitude},${point1.latitude};${point2.longitude},${point2.latitude}?overview=full&geometries=polyline';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final route = data['routes'][0];
        final geometry = route['geometry'];
        final distance = route['distance'] / 1000.0; // convert to km
        final duration = route['duration'] / 60.0; // convert to minutes

        final polylinePoints = PolylinePoints();
        final points = polylinePoints.decodePolyline(geometry);
        final latLngPoints = points
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();

        final result = {
          'points': latLngPoints,
          'distance': distance,
          'duration': duration,
        };
        _cache[cacheKey] = result;
        await _persistCache();
        return result;
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error getting route from OSRM: $e');
    }
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }
    // Fallback to straight line
    final fallback = {
      'points': [
        LatLng(point1.latitude, point1.longitude),
        LatLng(point2.latitude, point2.longitude),
      ],
      'distance': MapService.getDistance(point1, point2),
      'duration': 0.0,
    };
    _cache[cacheKey] = fallback;
    await _persistCache();
    return fallback;
  }

  Future<Map<String, dynamic>> getRouteMulti(List<Location> points) async {
    await _loadCache();
    if (points.length < 2) {
      return {
        'points': [],
        'distance': 0.0,
        'duration': 0.0,
      };
    }
    final cacheKey = points
        .map((p) => '${p.latitude},${p.longitude}')
        .join(';');
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }
    try {
      final coords = points
          .map((p) => '${p.longitude},${p.latitude}')
          .join(';');
      final url =
          'https://router.project-osrm.org/route/v1/driving/$coords?overview=full&geometries=polyline';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final route = data['routes'][0];
        final geometry = route['geometry'];
        final distance = route['distance'] / 1000.0;
        final duration = route['duration'] / 60.0;

        final polylinePoints = PolylinePoints();
        final decoded = polylinePoints.decodePolyline(geometry);
        final latLngPoints = decoded
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();

        final result = {
          'points': latLngPoints,
          'distance': distance,
          'duration': duration,
        };
        _cache[cacheKey] = result;
        await _persistCache();
        return result;
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error getting multi-stop route from OSRM: $e');
    }
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }
    final fallbackPoints = points
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();
    final fallback = {
      'points': fallbackPoints,
      'distance': 0.0,
      'duration': 0.0,
    };
    _cache[cacheKey] = fallback;
    await _persistCache();
    return fallback;
  }
}
