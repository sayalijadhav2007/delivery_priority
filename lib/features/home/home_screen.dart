import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:dual_role_delivery_app/core/widgets/gradient_button.dart';
import 'package:dual_role_delivery_app/core/widgets/role_session_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Priority System'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.delivery_dining_sharp,
                      size: 80,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome to the Future of Delivery',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This app demonstrates an intelligent system for prioritizing delivery orders beyond a simple "first-come, first-served" model.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (authState.role == UserRole.manager) ...[
                      const SizedBox(height: 24),
                      const RoleSessionBanner(),
                      const SizedBox(height: 12),
                      GradientButton(
                        onPressed: () => context.push('/orders/new'),
                        label: 'Add Order',
                        icon: Icons.add_circle_outline,
                        colors: const [Color(0xFFFF4DA6), Color(0xFF7B5CFF)],
                      ),
                    ],
                    const SizedBox(height: 48),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/dashboard'),
                      icon: const Icon(Icons.dashboard_customize),
                      label: Text(authState.role == UserRole.driver
                          ? 'Driver Console'
                          : 'Live Priority Dashboard'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/orders'),
                      icon: const Icon(Icons.list_alt),
                      label: const Text('View All Active Orders'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/reviews'),
                      icon: const Icon(Icons.reviews),
                      label: const Text('Customer Reviews & Impact'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/notifications'),
                      icon: const Icon(Icons.notifications_outlined),
                      label: const Text('Notifications'),
                    ),
                    if (authState.role == UserRole.manager) ...[
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/assignments'),
                        icon: const Icon(Icons.assignment_ind_outlined),
                        label: const Text('Driver Assignments'),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/sla'),
                        icon: const Icon(Icons.timer_outlined),
                        label: const Text('SLA Monitoring'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
