import 'package:dual_role_delivery_app/core/widgets/scaffold_with_bottom_nav.dart';
import 'package:dual_role_delivery_app/features/auth/auth_controller.dart';
import 'package:dual_role_delivery_app/features/auth/login_screen.dart';
import 'package:dual_role_delivery_app/features/home/home_screen.dart';
import 'package:dual_role_delivery_app/features/map/map_screen.dart';
import 'package:dual_role_delivery_app/features/map/map_route_args.dart';
import 'package:dual_role_delivery_app/features/notifications_screen.dart';
import 'package:dual_role_delivery_app/features/driver_assignment_screen.dart';
import 'package:dual_role_delivery_app/features/sla_monitoring_screen.dart';
import 'package:dual_role_delivery_app/features/orders/order_details_screen.dart';
import 'package:dual_role_delivery_app/features/orders/add_order_screen.dart';
import 'package:dual_role_delivery_app/features/orders/order_history_screen.dart';
import 'package:dual_role_delivery_app/features/orders/orders_list_screen.dart';
import 'package:dual_role_delivery_app/features/priority_dashboard/priority_dashboard_screen.dart';
import 'package:dual_role_delivery_app/features/reviews/reviews_ratings_screen.dart';
import 'package:dual_role_delivery_app/features/settings/settings_screen.dart';
import 'package:dual_role_delivery_app/domain/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  final isDriver = authState.role == UserRole.driver;

  return GoRouter(
    initialLocation: '/login',
    navigatorKey: _rootNavigatorKey,
    redirect: (context, state) {
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isLoading = authState.status == AuthStatus.loading;
      final isLoggingIn = state.matchedLocation == '/login';
      final location = state.uri.path;
      final driverAllowed = location == '/dashboard' || location == '/map';

      if (isLoading) {
        return null;
      }
      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }
      if (isAuthenticated && isLoggingIn) {
        return isDriver ? '/dashboard' : '/home';
      }
      if (isAuthenticated && isDriver && !driverAllowed) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithBottomNav(navigationShell: navigationShell);
        },
        branches: [
          if (!isDriver)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const PriorityDashboardScreen(),
              ),
            ],
          ),
          if (!isDriver)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Other routes that are not part of the bottom navigation
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersListScreen(),
      ),
      GoRoute(
        path: '/orders/new',
        builder: (context, state) => const AddOrderScreen(),
      ),
      GoRoute(
        path: '/orders/history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/order-details/:id',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: OrderDetailsScreen(orderId: orderId),
            transitionsBuilder: (context, animation, secondary, child) {
              final tween = Tween(
                begin: const Offset(0.0, 0.05),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic));
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: animation.drive(tween), child: child),
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/map',
        pageBuilder: (context, state) {
          final args = state.extra as MapRouteArgs;
          return CustomTransitionPage(
            key: state.pageKey,
            child: MapScreen(args: args),
            transitionsBuilder: (context, animation, secondary, child) {
              final tween = Tween(
                begin: const Offset(0.0, 0.1),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic));
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: animation.drive(tween), child: child),
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/reviews',
        builder: (context, state) => const ReviewsRatingsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/assignments',
        builder: (context, state) => const DriverAssignmentScreen(),
      ),
      GoRoute(
        path: '/sla',
        builder: (context, state) => const SlaMonitoringScreen(),
      ),
    ],
  );
});
