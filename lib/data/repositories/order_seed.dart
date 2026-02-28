import 'dart:math';

import 'package:dual_role_delivery_app/core/utils/mumbai_areas.dart';
import 'package:dual_role_delivery_app/domain/models/customer_review.dart';
import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';

class OrderSeedFactory {
  final Random _random = Random();

  List<Order> createSeedOrders({int count = 12}) {
    return List.generate(count, (index) => _createRandomOrder(index));
  }

  Order _createRandomOrder(int index) {
    final restaurant = _restaurants[_random.nextInt(_restaurants.length)];
    final area = mumbaiAreas[_random.nextInt(mumbaiAreas.length)];
    final assignDriver = _random.nextBool();
    final driver = _drivers[_random.nextInt(_drivers.length)];
    return Order(
      id: 'ORD-${index.toString().padLeft(3, '0')}',
      customerName: _customerNames[_random.nextInt(_customerNames.length)],
      foodName: restaurant['name'] as String,
      pickup: restaurant['location'] as Location,
      destination: Location(
        area.location.latitude + _random.nextDouble() * 0.01 - 0.005,
        area.location.longitude + _random.nextDouble() * 0.01 - 0.005,
      ),
      deliveryAddress: area.label,
      urgency: FoodUrgency.values[_random.nextInt(FoodUrgency.values.length)],
      customerReview: CustomerReview(rating: 3.5 + _random.nextDouble() * 1.5),
      orderTime:
          DateTime.now().subtract(Duration(minutes: _random.nextInt(40))),
      status: OrderStatus.assigned,
      assignedDriverId: assignDriver ? driver['id'] as String : null,
      assignedDriverName: assignDriver ? driver['name'] as String : null,
    );
  }
}

const _customerNames = ['Aarav', 'Diya', 'Ishaan', 'Meera', 'Riya', 'Kabir'];
final _restaurants = [
  {'name': 'Borivali Bites', 'location': const Location(19.2307, 72.8567)},
  {'name': 'Kandivali Kitchen', 'location': const Location(19.2048, 72.8517)},
  {'name': 'Malad Masala', 'location': const Location(19.1860, 72.8485)},
  {'name': 'Goregaon Grill', 'location': const Location(19.1663, 72.8526)},
  {'name': 'Andheri Aromas', 'location': const Location(19.1197, 72.8468)},
];

final _drivers = [
  {'id': 'DRV-001', 'name': 'Ava'},
  {'id': 'DRV-002', 'name': 'Noah'},
  {'id': 'DRV-003', 'name': 'Maya'},
  {'id': 'DRV-004', 'name': 'Leo'},
];
