class Order {
  final String id;
  final String consumerId;
  final List<OrderItem> items;
  final double totalAmount;
  final String
      status; // 'pending', 'confirmed', 'preparing', 'ready', 'delivered'
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? deliveryAddress;
  final String? relayId;
  final DateTime? receivedAtRelayAt;
  final DateTime? deliveredToConsumerAt;
  final String? notes;

  const Order({
    required this.id,
    required this.consumerId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.deliveryAddress,
    this.relayId,
    this.receivedAtRelayAt,
    this.deliveredToConsumerAt,
    this.notes,
  });

  Order copyWith({
    String? id,
    String? consumerId,
    List<OrderItem>? items,
    double? totalAmount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? deliveryAddress,
    String? relayId,
    DateTime? receivedAtRelayAt,
    DateTime? deliveredToConsumerAt,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      consumerId: consumerId ?? this.consumerId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      relayId: relayId ?? this.relayId,
      receivedAtRelayAt: receivedAtRelayAt ?? this.receivedAtRelayAt,
      deliveredToConsumerAt:
          deliveredToConsumerAt ?? this.deliveredToConsumerAt,
      notes: notes ?? this.notes,
    );
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final String producerName;
  final int quantity;
  final String unit;
  final double unitPrice;
  final double totalPrice;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.producerName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalPrice,
  });

  OrderItem copyWith({
    String? id,
    String? orderId,
    String? productId,
    String? productName,
    String? producerName,
    int? quantity,
    String? unit,
    double? unitPrice,
    double? totalPrice,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      producerName: producerName ?? this.producerName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}
