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
    required double latitude,
    required double longitude,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final productData = {
        'producer_id': producerId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'latitude': latitude,
        'longitude': longitude,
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

  /// Delete a product
  Future<void> deleteProduct(String productId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabase.from('products').delete().eq('id', productId);
      _products.removeWhere((p) => p.id == productId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression du produit: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear current position
  void clearCurrentPosition() {
    _currentPosition = null;
    notifyListeners();
  }
}
