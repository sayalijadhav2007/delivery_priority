import 'dart:convert';

import 'package:dual_role_delivery_app/data/repositories/order_seed.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/repositories/order_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderRepositoryImpl implements OrderRepository {
  static const _ordersKey = 'orders_cache';
  final OrderSeedFactory _seedFactory = OrderSeedFactory();

  @override
  Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_ordersKey);
    if (jsonString == null || jsonString.isEmpty) {
      final seeded = _seedFactory.createSeedOrders();
      await saveOrders(seeded);
      return seeded;
    }
    final decoded = json.decode(jsonString) as List<dynamic>;
    return decoded
        .map((row) => Order.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_ordersKey, encoded);
  }

  @override
  Future<void> updateOrder(Order order) async {
    final orders = await getOrders();
    final index = orders.indexWhere((o) => o.id == order.id);
    if (index >= 0) {
      orders[index] = order;
      await saveOrders(orders);
    }
  }
}
