import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';
import 'package:flutter/material.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool isTopPriority;
  final bool isSlaRisk;

  const OrderCard({
    super.key,
    required this.order,
    this.isTopPriority = false,
    this.isSlaRisk = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = isTopPriority
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest;

    return Hero(
      tag: 'order-${order.id}',
      child: Card(
        elevation: isTopPriority ? 4 : 1,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isTopPriority
              ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 12),
              _buildFoodDetails(theme),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatusChip(order.status),
                  if (isSlaRisk) ...[
                    const SizedBox(width: 8),
                    _buildRiskChip(),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  return _buildPriorityDetails(theme, constraints.maxWidth);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          order.customerName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              order.id,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (order.batchId != null)
              Text(
                order.batchId!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFoodDetails(ThemeData theme) {
    return Row(
      children: [
        Icon(Icons.fastfood, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            order.foodName,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityDetails(ThemeData theme, double maxWidth) {
    final compact = maxWidth < 360;
    final items = [
      _buildDetailItem(
        theme,
        'Score',
        order.priorityScore.toStringAsFixed(1),
        Icons.star_border,
        theme.colorScheme.primary,
      ),
      _buildDetailItem(
        theme,
        'Driver',
        '${order.driverDistanceKm.toStringAsFixed(1)} km',
        Icons.navigation,
        Colors.teal.shade700,
      ),
      _buildDetailItem(
        theme,
        'Urgency',
        order.urgency.name.toUpperCase(),
        Icons.timer,
        order.urgency.color,
      ),
      if (!compact)
        _buildDetailItem(
          theme,
          'Rating',
          order.customerReview.rating.toStringAsFixed(1),
          Icons.reviews_outlined,
          Colors.amber.shade700,
        ),
      if (!compact)
        _buildDetailItem(
          theme,
          'Distance',
          '${order.distanceInKm.toStringAsFixed(1)} km',
          Icons.map_outlined,
          Colors.green.shade700,
        ),
      if (!compact)
        _buildDetailItem(
          theme,
          'ETA',
          '${order.eta.inMinutes} min',
          Icons.timer_outlined,
          Colors.blue.shade700,
        ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        alignment: WrapAlignment.spaceBetween,
        children: items,
      ),
    );
  }

  Widget _buildDetailItem(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    return Chip(
      avatar: Icon(status.icon, size: 18, color: Colors.white),
      backgroundColor: status.color,
      label: Text(
        status.label,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildRiskChip() {
    return Chip(
      avatar: const Icon(Icons.warning_amber_rounded,
          size: 18, color: Colors.white),
      backgroundColor: Colors.red.shade400,
      label: const Text(
        'SLA Risk',
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}
