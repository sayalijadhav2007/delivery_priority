import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewsRatingsScreen extends ConsumerWidget {
  const ReviewsRatingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(orderControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews & Priority Impact'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_half,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'How Customer Ratings Affect Priority',
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'To reward loyalty and improve service for good customers, a ratings-based weight is added to the priority score.\n\n- 4.5 Stars or higher: +10 points\n- 3.5 to 4.4 Stars: +5 points\n- Below 3.5 Stars: +0 points',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ordersState.when(
              data: (orders) {
                return Column(
                  children: orders.map((order) {
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                            order.customerReview.rating.toStringAsFixed(1)),
                      ),
                      title: Text('Customer: ${order.customerName}'),
                      subtitle: Text(
                          'Rating: ${order.customerReview.rating.toStringAsFixed(1)} stars'),
                      trailing: Text(
                        '+${order.customerReview.weight} pts',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
