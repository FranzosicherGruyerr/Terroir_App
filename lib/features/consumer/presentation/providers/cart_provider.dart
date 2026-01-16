import 'package:flutter/material.dart';
import '../../../producer/domain/entities/product.dart';
import '../../data/repositories/consumer_repository.dart';
import '../../domain/entities/order.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  CartItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  double get totalPrice => product.price * quantity;
}

class CartProvider with ChangeNotifier {
  final ConsumerRepository _repository;

  CartProvider(this._repository);

  final Map<String, CartItem> _items = {};
  String? _selectedRelayId;

  Map<String, CartItem> get items => _items;

  String? get selectedRelayId => _selectedRelayId;

  int get itemCount => _items.length;

  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Add product to cart
  void addItem(Product product, {int quantity = 1}) {
    final currentQuantity = getProductQuantity(product.id);
    final newTotalQuantity = currentQuantity + quantity;

    if (newTotalQuantity > product.quantity) {
      throw Exception(
          'Quantité demandée supérieure au stock disponible (${product.quantity} ${product.unit})');
    }

    if (_items.containsKey(product.id)) {
      _items[product.id] = _items[product.id]!.copyWith(
        quantity: newTotalQuantity,
      );
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  /// Remove product from cart
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  /// Update quantity of a product in cart
  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
    } else if (_items.containsKey(productId)) {
      final product = _items[productId]!.product;
      if (quantity > product.quantity) {
        throw Exception(
            'Quantité demandée supérieure au stock disponible (${product.quantity} ${product.unit})');
      }
      _items[productId] = _items[productId]!.copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  /// Clear entire cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Check if product is in cart
  bool containsProduct(String productId) {
    return _items.containsKey(productId);
  }

  /// Get quantity of specific product in cart
  int getProductQuantity(String productId) {
    return _items[productId]?.quantity ?? 0;
  }

  /// Get cart item for specific product
  CartItem? getCartItem(String productId) {
    return _items[productId];
  }

  /// Set selected relay
  void setSelectedRelay(String relayId) {
    _selectedRelayId = relayId;
    notifyListeners();
  }

  /// Place order
  Future<void> placeOrder(String consumerId) async {
    if (_selectedRelayId == null) {
      throw Exception('Aucun point relais sélectionné');
    }
    if (_items.isEmpty) {
      throw Exception('Le panier est vide');
    }

    final orderItems = _items.values
        .map((item) => OrderItem(
              id: '',
              orderId: '', // Will be set after order creation
              productId: item.product.id,
              productName: item.product.name,
              producerName: item.product.producerName ?? 'Unknown',
              quantity: item.quantity,
              unit: item.product.unit,
              unitPrice: 1.0, // Placeholder
              totalPrice: item.totalPrice,
            ))
        .toList();

    final total = totalAmount;

    try {
      await _repository.createOrder(
        consumerId: consumerId,
        items: orderItems,
        totalAmount: total,
        deliveryAddress: null,
        relayId: _selectedRelayId,
        notes: 'Pickup at relay point',
      );
      clearCart();
      _selectedRelayId = null;
      notifyListeners();
    } catch (e) {
      throw Exception('Erreur lors de la création de la commande: $e');
    }
  }
}
