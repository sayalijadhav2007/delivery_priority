import 'package:dual_role_delivery_app/data/repositories/order_seed.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/repositories/order_repository.dart';

/// A mock implementation of the [OrderRepository] that generates random orders.
/// This is used for simulation and testing purposes.
class MockOrderRepository implements OrderRepository {
  final OrderSeedFactory _seedFactory = OrderSeedFactory();

  @override
  Future<List<Order>> getOrders() async {
    // Simulate a network delay
    await Future.delayed(const Duration(milliseconds: 600));

    return _seedFactory.createSeedOrders();
  }

  @override
  Future<void> saveOrders(List<Order> orders) async {}

  @override
  Future<void> updateOrder(Order order) async {}
}
