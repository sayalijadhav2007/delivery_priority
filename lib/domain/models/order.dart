import 'package:dual_role_delivery_app/domain/models/customer_review.dart';
import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/order_status.dart';

/// Represents a single delivery order.
class Order {
  final String id;
  final String customerName;
  final String foodName;
  final Location pickup;
  final Location destination;
  final FoodUrgency urgency;
  final CustomerReview customerReview;
  final DateTime orderTime;
  final OrderStatus status;
  final String? batchId;
  final String? assignedDriverId;
  final String? assignedDriverName;
  final String? customerContact;
  final String? deliveryAddress;
  final String? orderItems;
  final double? totalAmount;

  // Calculated fields
  double priorityScore;
  double distanceInKm;
  Duration eta;
  double driverDistanceKm;
  Duration etaToPickup;
  Duration etaToDropoff;

  Order({
    required this.id,
    required this.customerName,
    required this.foodName,
    required this.pickup,
    required this.destination,
    required this.urgency,
    required this.customerReview,
    required this.orderTime,
    this.status = OrderStatus.assigned,
    this.batchId,
    this.assignedDriverId,
    this.assignedDriverName,
    this.customerContact,
    this.deliveryAddress,
    this.orderItems,
    this.totalAmount,
    this.priorityScore = 0.0,
    this.distanceInKm = 0.0,
    this.eta = Duration.zero,
    this.driverDistanceKm = 0.0,
    this.etaToPickup = Duration.zero,
    this.etaToDropoff = Duration.zero,
  });

  Order copyWith({
    OrderStatus? status,
    String? batchId,
    String? assignedDriverId,
    String? assignedDriverName,
    double? priorityScore,
    double? distanceInKm,
    Duration? eta,
    double? driverDistanceKm,
    Duration? etaToPickup,
    Duration? etaToDropoff,
  }) {
    return Order(
      id: id,
      customerName: customerName,
      foodName: foodName,
      pickup: pickup,
      destination: destination,
      urgency: urgency,
      customerReview: customerReview,
      orderTime: orderTime,
      status: status ?? this.status,
      batchId: batchId ?? this.batchId,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      assignedDriverName: assignedDriverName ?? this.assignedDriverName,
      priorityScore: priorityScore ?? this.priorityScore,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      eta: eta ?? this.eta,
      driverDistanceKm: driverDistanceKm ?? this.driverDistanceKm,
      etaToPickup: etaToPickup ?? this.etaToPickup,
      etaToDropoff: etaToDropoff ?? this.etaToDropoff,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'foodName': foodName,
      'pickup': pickup.toJson(),
      'destination': destination.toJson(),
      'urgency': urgency.name,
      'customerReview': customerReview.toJson(),
      'orderTime': orderTime.toIso8601String(),
      'status': status.name,
      'batchId': batchId,
      'assignedDriverId': assignedDriverId,
      'assignedDriverName': assignedDriverName,
      'customerContact': customerContact,
      'deliveryAddress': deliveryAddress,
      'orderItems': orderItems,
      'totalAmount': totalAmount,
      'priorityScore': priorityScore,
      'distanceInKm': distanceInKm,
      'etaMinutes': eta.inMinutes,
      'driverDistanceKm': driverDistanceKm,
      'etaToPickupMinutes': etaToPickup.inMinutes,
      'etaToDropoffMinutes': etaToDropoff.inMinutes,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      customerName: json['customerName'] as String,
      foodName: json['foodName'] as String,
      pickup: Location.fromJson(json['pickup'] as Map<String, dynamic>),
      destination: Location.fromJson(json['destination'] as Map<String, dynamic>),
      urgency: foodUrgencyFromName(json['urgency'] as String),
      customerReview:
          CustomerReview.fromJson(json['customerReview'] as Map<String, dynamic>),
      orderTime: DateTime.parse(json['orderTime'] as String),
      status: OrderStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => OrderStatus.assigned,
      ),
      batchId: json['batchId'] as String?,
      assignedDriverId: json['assignedDriverId'] as String?,
      assignedDriverName: json['assignedDriverName'] as String?,
      customerContact: json['customerContact'] as String?,
      deliveryAddress: json['deliveryAddress'] as String?,
      orderItems: json['orderItems'] as String?,
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      priorityScore: (json['priorityScore'] as num?)?.toDouble() ?? 0.0,
      distanceInKm: (json['distanceInKm'] as num?)?.toDouble() ?? 0.0,
      eta: Duration(minutes: (json['etaMinutes'] as num?)?.toInt() ?? 0),
      driverDistanceKm: (json['driverDistanceKm'] as num?)?.toDouble() ?? 0.0,
      etaToPickup:
          Duration(minutes: (json['etaToPickupMinutes'] as num?)?.toInt() ?? 0),
      etaToDropoff: Duration(
          minutes: (json['etaToDropoffMinutes'] as num?)?.toInt() ?? 0),
    );
  }
}
