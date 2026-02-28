import 'dart:async';

import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trafficProvider =
    StateNotifierProvider<TrafficController, TrafficLevel>((ref) {
  return TrafficController(ref);
});

class TrafficController extends StateNotifier<TrafficLevel> {
  final Ref _ref;
  Timer? _timer;

  TrafficController(this._ref) : super(TrafficLevel.low) {
    _applyFromSettings();
    _timer = Timer.periodic(const Duration(minutes: 10), (_) {
      _applyFromSettings();
    });
  }

  void setMode(TrafficMode mode) {
    _ref.read(settingsProvider.notifier).setTrafficMode(mode);
    _applyFromSettings();
  }

  void setManualLevel(TrafficLevel level) {
    _ref.read(settingsProvider.notifier).setManualTrafficLevel(level);
    state = level;
  }

  void _applyFromSettings() {
    final settings = _ref.read(settingsProvider);
    if (settings.trafficMode == TrafficMode.manual) {
      state = settings.manualTrafficLevel;
    } else {
      state = _trafficByTime();
    }
  }

  TrafficLevel _trafficByTime() {
    final hour = DateTime.now().hour;
    if ((hour >= 7 && hour <= 9) || (hour >= 16 && hour <= 19)) {
      return TrafficLevel.high;
    }
    if (hour >= 10 && hour <= 15) {
      return TrafficLevel.medium;
    }
    return TrafficLevel.low;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
