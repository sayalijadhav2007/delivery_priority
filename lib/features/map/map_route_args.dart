import 'package:dual_role_delivery_app/domain/models/order.dart';

class MapRouteArgs {
  final List<Order> orders;

  const MapRouteArgs._(this.orders);

  factory MapRouteArgs.single(Order order) {
    return MapRouteArgs._([order]);
  }

  factory MapRouteArgs.batch(List<Order> orders) {
    return MapRouteArgs._(orders);
  }

  bool get isBatch => orders.length > 1;
}
