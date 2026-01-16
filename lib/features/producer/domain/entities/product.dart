class Product {
  final String id;
  final String producerId;
  final String name;
  final int quantity;
  final String unit;
  final double price;
  final String address;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool isRetrieved;
  final DateTime createdAt;
  final DateTime? retrievedAt;
  final String category;
  final String? producerName;

  const Product({
    required this.id,
    required this.producerId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.price,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isAvailable,
    required this.isRetrieved,
    required this.createdAt,
    this.retrievedAt,
    required this.category,
    this.producerName,
  });

  Product copyWith({
    String? id,
    String? producerId,
    String? name,
    int? quantity,
    String? unit,
    double? price,
    String? address,
    double? latitude,
    double? longitude,
    bool? isAvailable,
    bool? isRetrieved,
    DateTime? createdAt,
    DateTime? retrievedAt,
    String? category,
    String? producerName,
  }) {
    return Product(
      id: id ?? this.id,
      producerId: producerId ?? this.producerId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isAvailable: isAvailable ?? this.isAvailable,
      isRetrieved: isRetrieved ?? this.isRetrieved,
      createdAt: createdAt ?? this.createdAt,
      retrievedAt: retrievedAt ?? this.retrievedAt,
      category: category ?? this.category,
      producerName: producerName ?? this.producerName,
    );
  }
}
