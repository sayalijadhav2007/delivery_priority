import 'dart:convert';

import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final double distanceWeight;
  final double urgencyWeight;
  final double ratingWeight;
  final double trafficWeight;
  final double driverDistanceWeight;
  final double priorityChangeThreshold;
  final int slaRiskMinutes;
  final TrafficMode trafficMode;
  final TrafficLevel manualTrafficLevel;

  const SettingsState({
    this.distanceWeight = 1.0,
    this.urgencyWeight = 1.0,
    this.ratingWeight = 1.0,
    this.trafficWeight = 1.0,
    this.driverDistanceWeight = 1.0,
    this.priorityChangeThreshold = 8.0,
    this.slaRiskMinutes = 40,
    this.trafficMode = TrafficMode.auto,
    this.manualTrafficLevel = TrafficLevel.low,
  });

  SettingsState copyWith({
    double? distanceWeight,
    double? urgencyWeight,
    double? ratingWeight,
    double? trafficWeight,
    double? driverDistanceWeight,
    double? priorityChangeThreshold,
    int? slaRiskMinutes,
    TrafficMode? trafficMode,
    TrafficLevel? manualTrafficLevel,
  }) {
    return SettingsState(
      distanceWeight: distanceWeight ?? this.distanceWeight,
      urgencyWeight: urgencyWeight ?? this.urgencyWeight,
      ratingWeight: ratingWeight ?? this.ratingWeight,
      trafficWeight: trafficWeight ?? this.trafficWeight,
      driverDistanceWeight: driverDistanceWeight ?? this.driverDistanceWeight,
      priorityChangeThreshold:
          priorityChangeThreshold ?? this.priorityChangeThreshold,
      slaRiskMinutes: slaRiskMinutes ?? this.slaRiskMinutes,
      trafficMode: trafficMode ?? this.trafficMode,
      manualTrafficLevel: manualTrafficLevel ?? this.manualTrafficLevel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'distanceWeight': distanceWeight,
      'urgencyWeight': urgencyWeight,
      'ratingWeight': ratingWeight,
      'trafficWeight': trafficWeight,
      'driverDistanceWeight': driverDistanceWeight,
      'priorityChangeThreshold': priorityChangeThreshold,
      'slaRiskMinutes': slaRiskMinutes,
      'trafficMode': trafficMode.name,
      'manualTrafficLevel': manualTrafficLevel.name,
    };
  }

  factory SettingsState.fromJson(Map<String, dynamic> json) {
    return SettingsState(
      distanceWeight: (json['distanceWeight'] as num?)?.toDouble() ?? 1.0,
      urgencyWeight: (json['urgencyWeight'] as num?)?.toDouble() ?? 1.0,
      ratingWeight: (json['ratingWeight'] as num?)?.toDouble() ?? 1.0,
      trafficWeight: (json['trafficWeight'] as num?)?.toDouble() ?? 1.0,
      driverDistanceWeight:
          (json['driverDistanceWeight'] as num?)?.toDouble() ?? 1.0,
      priorityChangeThreshold:
          (json['priorityChangeThreshold'] as num?)?.toDouble() ?? 8.0,
      slaRiskMinutes: (json['slaRiskMinutes'] as num?)?.toInt() ?? 40,
      trafficMode: (json['trafficMode'] as String?) == 'manual'
          ? TrafficMode.manual
          : TrafficMode.auto,
      manualTrafficLevel: trafficLevelFromName(
          (json['manualTrafficLevel'] as String?) ?? 'low'),
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController();
});

class SettingsController extends StateNotifier<SettingsState> {
  static const _prefsKey = 'app_settings';

  SettingsController() : super(const SettingsState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_prefsKey);
    if (jsonString == null || jsonString.isEmpty) return;
    final jsonData = json.decode(jsonString) as Map<String, dynamic>;
    state = SettingsState.fromJson(jsonData);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, json.encode(state.toJson()));
  }

  void setDistanceWeight(double weight) {
    state = state.copyWith(distanceWeight: weight);
    _save();
  }

  void setUrgencyWeight(double weight) {
    state = state.copyWith(urgencyWeight: weight);
    _save();
  }

  void setRatingWeight(double weight) {
    state = state.copyWith(ratingWeight: weight);
    _save();
  }

  void setTrafficWeight(double weight) {
    state = state.copyWith(trafficWeight: weight);
    _save();
  }

  void setDriverDistanceWeight(double weight) {
    state = state.copyWith(driverDistanceWeight: weight);
    _save();
  }

  void setPriorityChangeThreshold(double value) {
    state = state.copyWith(priorityChangeThreshold: value);
    _save();
  }

  void setSlaRiskMinutes(int value) {
    state = state.copyWith(slaRiskMinutes: value);
    _save();
  }

  void setTrafficMode(TrafficMode mode) {
    state = state.copyWith(trafficMode: mode);
    _save();
  }

  void setManualTrafficLevel(TrafficLevel level) {
    state = state.copyWith(manualTrafficLevel: level);
    _save();
  }
}
