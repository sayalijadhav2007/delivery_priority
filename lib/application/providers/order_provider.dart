import 'package:dual_role_delivery_app/data/repositories/mock_order_repository.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderRepositoryProvider = Provider<MockOrderRepository>((ref) {
  return MockOrderRepository();
});

final ordersProvider = FutureProvider<List<Order>>((ref) {
  final orderRepository = ref.watch(orderRepositoryProvider);
  return orderRepository.getOrders();
});
