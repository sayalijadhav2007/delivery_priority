import 'package:dual_role_delivery_app/domain/models/driver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final driverProvider = Provider<List<Driver>>((ref) {
  return const [
    Driver(id: 'DRV-001', name: 'Ava'),
    Driver(id: 'DRV-002', name: 'Noah'),
    Driver(id: 'DRV-003', name: 'Maya'),
    Driver(id: 'DRV-004', name: 'Leo'),
  ];
});
