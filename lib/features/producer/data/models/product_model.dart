import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.producerId,
    required super.name,
    required super.quantity,
    required super.unit,
    required super.price,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.isAvailable,
    required super.isRetrieved,
    required super.createdAt,
    super.retrievedAt,
    required super.category,
    super.producerName,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      producerId: map['producer_id'] as String,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      unit: map['unit'] as String,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String? ?? '',
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      isAvailable: map['is_available'] as bool? ?? true,
      isRetrieved: map['is_retrieved'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      retrievedAt: map['retrieved_at'] != null
          ? DateTime.parse(map['retrieved_at'] as String)
          : null,
      category: map['category'] as String,
      producerName: map['profiles']?['username'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'producer_id': producerId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'price': price,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'is_available': isAvailable,
      'is_retrieved': isRetrieved,
      'created_at': createdAt.toIso8601String(),
      'retrieved_at': retrievedAt?.toIso8601String(),
      'category': category,
    };
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      producerId: product.producerId,
      name: product.name,
      quantity: product.quantity,
      unit: product.unit,
      price: product.price,
      address: product.address,
      latitude: product.latitude,
      longitude: product.longitude,
      isAvailable: product.isAvailable,
      isRetrieved: product.isRetrieved,
      createdAt: product.createdAt,
      retrievedAt: product.retrievedAt,
      category: product.category,
      producerName: product.producerName,
    );
  }
}
