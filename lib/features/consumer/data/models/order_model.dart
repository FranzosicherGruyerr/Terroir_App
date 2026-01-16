import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.consumerId,
    required super.items,
    required super.totalAmount,
    required super.status,
    required super.createdAt,
    super.updatedAt,
    super.deliveryAddress,
    super.relayId,
    super.receivedAtRelayAt,
    super.deliveredToConsumerAt,
    super.notes,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as String,
      consumerId: map['consumer_id'] as String,
      items: [], // Will be populated separately from order_items table
      totalAmount: (map['total_amount'] as num).toDouble(),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      deliveryAddress: map['delivery_address'] as String?,
      relayId: map['relay_id'] as String?,
      receivedAtRelayAt: map['received_at_relay_at'] != null
          ? DateTime.parse(map['received_at_relay_at'] as String)
          : null,
      deliveredToConsumerAt: map['delivered_to_consumer_at'] != null
          ? DateTime.parse(map['delivered_to_consumer_at'] as String)
          : null,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'consumer_id': consumerId,
      'total_amount': totalAmount,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'delivery_address': deliveryAddress,
      'relay_id': relayId,
      'received_at_relay_at': receivedAtRelayAt?.toIso8601String(),
      'delivered_to_consumer_at': deliveredToConsumerAt?.toIso8601String(),
      'notes': notes,
    };
  }

  factory OrderModel.fromEntity(Order order) {
    return OrderModel(
      id: order.id,
      consumerId: order.consumerId,
      items: order.items,
      totalAmount: order.totalAmount,
      status: order.status,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      deliveryAddress: order.deliveryAddress,
      relayId: order.relayId,
      receivedAtRelayAt: order.receivedAtRelayAt,
      deliveredToConsumerAt: order.deliveredToConsumerAt,
      notes: order.notes,
    );
  }
}
