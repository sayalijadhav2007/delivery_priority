import 'package:dual_role_delivery_app/application/providers/settings_provider.dart';
import 'package:dual_role_delivery_app/application/providers/traffic_provider.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_level.dart';
import 'package:dual_role_delivery_app/domain/models/traffic_mode.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/core/widgets/role_session_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsController = ref.read(settingsProvider.notifier);
    final authState = ref.watch(authControllerProvider);
    final trafficController = ref.read(trafficProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Simulation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (authState.role == UserRole.manager) ...[
              const RoleSessionBanner(),
              const SizedBox(height: 24),
            ],
            Text('Role', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(
                    value: UserRole.driver, label: Text('Delivery Man')),
                ButtonSegment(value: UserRole.manager, label: Text('Manager')),
              ],
              selected: {authState.role},
              onSelectionChanged: (selection) {
                ref
                    .read(authControllerProvider.notifier)
                    .setRole(selection.first);
              },
            ),
            const SizedBox(height: 24),
            Text('Traffic Mode', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            SegmentedButton<TrafficMode>(
              segments: const [
                ButtonSegment(value: TrafficMode.auto, label: Text('Auto')),
                ButtonSegment(
                    value: TrafficMode.manual, label: Text('Manual')),
              ],
              selected: {settings.trafficMode},
              onSelectionChanged: (selection) {
                trafficController.setMode(selection.first);
              },
            ),
            const SizedBox(height: 12),
            if (settings.trafficMode == TrafficMode.manual)
              SegmentedButton<TrafficLevel>(
                segments: const [
                  ButtonSegment(value: TrafficLevel.low, label: Text('Low')),
                  ButtonSegment(
                      value: TrafficLevel.medium, label: Text('Medium')),
                  ButtonSegment(value: TrafficLevel.high, label: Text('High')),
                ],
                selected: {settings.manualTrafficLevel},
                onSelectionChanged: (selection) {
                  trafficController.setManualLevel(selection.first);
                },
              ),
            const SizedBox(height: 24),
            Text('Priority Weight Adjustments',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildSlider(
              context: context,
              label: 'Food Urgency Weight',
              value: settings.urgencyWeight,
              onChanged: (value) => settingsController.setUrgencyWeight(value),
            ),
            _buildSlider(
              context: context,
              label: 'Distance Factor Weight',
              value: settings.distanceWeight,
              onChanged: (value) => settingsController.setDistanceWeight(value),
            ),
            _buildSlider(
              context: context,
              label: 'Driver Proximity Weight',
              value: settings.driverDistanceWeight,
              onChanged: (value) =>
                  settingsController.setDriverDistanceWeight(value),
            ),
            _buildSlider(
              context: context,
              label: 'Customer Rating Weight',
              value: settings.ratingWeight,
              onChanged: (value) => settingsController.setRatingWeight(value),
            ),
            _buildSlider(
              context: context,
              label: 'Traffic Factor Weight',
              value: settings.trafficWeight,
              onChanged: (value) => settingsController.setTrafficWeight(value),
            ),
            const SizedBox(height: 24),
            Text('Alerts', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildSlider(
              context: context,
              label: 'Priority Change Threshold',
              value: settings.priorityChangeThreshold,
              min: 2,
              max: 20,
              divisions: 18,
              onChanged: (value) =>
                  settingsController.setPriorityChangeThreshold(value),
            ),
            _buildSlider(
              context: context,
              label: 'SLA Risk (minutes)',
              value: settings.slaRiskMinutes.toDouble(),
              min: 20,
              max: 90,
              divisions: 14,
              onChanged: (value) =>
                  settingsController.setSlaRiskMinutes(value.round()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider({
    required BuildContext context,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    double min = 0,
    double max = 2,
    int divisions = 20,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.titleLarge),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: value,
                    min: min,
                    max: max,
                    divisions: divisions,
                    label: value.toStringAsFixed(1),
                    onChanged: onChanged,
                  ),
                ),
                Text(value.toStringAsFixed(1),
                    style: theme.textTheme.titleMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
