import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RoleSessionBanner extends ConsumerWidget {
  const RoleSessionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    if (authState.role != UserRole.manager) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user_outlined),
                const SizedBox(width: 12),
                Text(
                  'Logged in as Manager',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  await ref
                      .read(authControllerProvider.notifier)
                      .setRole(UserRole.driver);
                  if (context.mounted) {
                    context.go('/dashboard');
                  }
                },
                child: const Text('Switch to Delivery Man'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
