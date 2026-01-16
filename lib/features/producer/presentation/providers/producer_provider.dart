import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/product_model.dart';
import '../../domain/entities/product.dart';

class ProducerProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Product> _products = [];
  Position? _currentPosition;

  bool get isLoading => _isLoading;
  List<Product> get products => _products;
  Position? get currentPosition => _currentPosition;

  /// Load products for the current producer
  Future<void> loadProducts(String producerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('producer_id', producerId)
          .order('created_at', ascending: false);

      _products = response.map((json) => ProductModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des produits: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get current GPS position
  Future<void> getCurrentPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Les services de localisation sont désactivés');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Les permissions de localisation sont refusées');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Les permissions de localisation sont définitivement refusées');
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      notifyListeners();
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la position: $e');
    }
  }

  /// Add a new product
  Future<void> addProduct({
    required String producerId,
    required String name,
    required int quantity,
    required String unit,
    required double price,
    required String address,
    required double latitude,
    required double longitude,
    required String category,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final productData = {
        'producer_id': producerId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'price': price,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'category': category,
        'is_available': true,
        'is_retrieved': false,
      };

      final response = await _supabase
          .from('products')
          .insert(productData)
          .select()
          .single();

      final newProduct = ProductModel.fromMap(response);
      _products.insert(0, newProduct);
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout du produit: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark product as retrieved
  Future<void> markAsRetrieved(String productId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('products')
          .update({
            'is_retrieved': true,
            'retrieved_at': DateTime.now().toIso8601String(),
          })
          .eq('id', productId)
          .select()
          .single();

      final updatedProduct = ProductModel.fromMap(response);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
    } catch (e) {
      throw Exception('Erreur lors de la validation de récupération: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update a product
  Future<void> updateProduct({
    required String productId,
    required String name,
    required int quantity,
    required String unit,
    required String category,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('products')
          .update({
            'name': name,
            'quantity': quantity,
            'unit': unit,
            'category': category,
          })
          .eq('id', productId)
          .select()
          .single();

      final updatedProduct = ProductModel.fromMap(response);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du produit: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Archive a product (soft delete)
  Future<void> archiveProduct(String productId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('products')
          .update({'is_retrieved': true})
          .eq('id', productId)
          .select()
          .single();

      final updatedProduct = ProductModel.fromMap(response);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
    } catch (e) {
      throw Exception('Erreur lors de l\'archivage du produit: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load orders for the current producer
  Future<List<Map<String, dynamic>>> loadProducerOrders(
      String producerId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('*, order_items(*, products(name, unit))')
          .eq('status', 'pending'); // Only pending orders for now

      // Filter orders that have items from this producer
      final producerOrders = response.where((order) {
        final items = order['order_items'] as List<dynamic>;
        return items
            .any((item) => item['products']['producer_id'] == producerId);
      }).toList();

      return producerOrders;
    } catch (e) {
      throw Exception('Erreur lors du chargement des commandes: $e');
    }
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _supabase.from('orders').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', orderId);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du statut: $e');
    }
  }

  /// Get producer statistics
  Future<Map<String, dynamic>> getProducerStatistics(String producerId) async {
    try {
      // Get total products
      final productsResponse = await _supabase
          .from('products')
          .select('id')
          .eq('producer_id', producerId)
          .eq('is_retrieved', false);

      // Get sold products (retrieved)
      final soldResponse = await _supabase
          .from('products')
          .select('id')
          .eq('producer_id', producerId)
          .eq('is_retrieved', true);

      // Get pending orders
      final ordersResponse = await _supabase
          .from('orders')
          .select('*, order_items(*, products!inner(name, producer_id))')
          .eq('status', 'pending')
          .eq('order_items.products.producer_id', producerId);

      return {
        'totalProducts': productsResponse.length,
        'soldProducts': soldResponse.length,
        'pendingOrders': ordersResponse.length,
      };
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }

  /// Clear current position
  void clearCurrentPosition() {
    _currentPosition = null;
    notifyListeners();
  }
}
