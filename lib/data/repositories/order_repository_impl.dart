import 'package:dual_role_delivery_app/domain/repositories/order_repository.dart';

import 'order_repository_prefs.dart'
    if (dart.library.io) 'order_repository_sqlite.dart'
    if (dart.library.html) 'order_repository_prefs.dart';

OrderRepository createOrderRepository() {
  return OrderRepositoryImpl();
}
