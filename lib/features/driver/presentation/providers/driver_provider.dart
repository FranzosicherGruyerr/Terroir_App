import 'package:flutter/material.dart';
import '../../data/repositories/driver_repository.dart';
import '../../../producer/domain/entities/product.dart';

class DriverProvider with ChangeNotifier {
  final DriverRepository _repository;

  DriverProvider(this._repository);

  List<Product> _availablePickups = [];
  bool _isLoading = false;

  List<Product> get availablePickups => _availablePickups;
  bool get isLoading => _isLoading;

  /// Load available pickups
  Future<void> loadAvailablePickups() async {
    _isLoading = true;
    notifyListeners();
    try {
      _availablePickups = await _repository.fetchAvailablePickups();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Collect product and remove from list
  Future<void> collectProduct(String productId) async {
    try {
      await _repository.collectProduct(productId);
      _availablePickups.removeWhere((product) => product.id == productId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
