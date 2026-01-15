class Product {
  final String id;
  final String producerId;
  final String name;
  final int quantity;
  final String unit;
  final double latitude;
  final double longitude;
  final bool isRetrieved;
  final DateTime createdAt;
  final DateTime? retrievedAt;

  const Product({
    required this.id,
    required this.producerId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.latitude,
    required this.longitude,
    required this.isRetrieved,
    required this.createdAt,
    this.retrievedAt,
  });

  Product copyWith({
    String? id,
    String? producerId,
    String? name,
    int? quantity,
    String? unit,
    double? latitude,
    double? longitude,
    bool? isRetrieved,
    DateTime? createdAt,
    DateTime? retrievedAt,
  }) {
    return Product(
      id: id ?? this.id,
      producerId: producerId ?? this.producerId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isRetrieved: isRetrieved ?? this.isRetrieved,
      createdAt: createdAt ?? this.createdAt,
      retrievedAt: retrievedAt ?? this.retrievedAt,
    );
  }
}
