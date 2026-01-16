import 'package:flutter/material.dart';
import '../../data/repositories/relay_repository.dart';
import '../../../consumer/domain/entities/order.dart';

class RelayProvider with ChangeNotifier {
  final RelayRepository _repository;

  RelayProvider(this._repository);

  List<Order> _incomingOrders = [];
  List<Order> _stockOrders = [];
  bool _isLoadingIncoming = false;
  bool _isLoadingStock = false;
  bool _isReceivingTour = false;

  List<Order> get incomingOrders => _incomingOrders;
  List<Order> get stockOrders => _stockOrders;
  bool get isLoadingIncoming => _isLoadingIncoming;
  bool get isLoadingStock => _isLoadingStock;
  bool get isReceivingTour => _isReceivingTour;

  /// Load incoming orders
  Future<void> loadIncomingOrders(String relayId) async {
    _isLoadingIncoming = true;
    notifyListeners();
    try {
      _incomingOrders = await _repository.fetchIncomingOrders(relayId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingIncoming = false;
      notifyListeners();
    }
  }

  /// Load stock orders
  Future<void> loadStockOrders(String relayId) async {
    _isLoadingStock = true;
    notifyListeners();
    try {
      _stockOrders = await _repository.fetchStockOrders(relayId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingStock = false;
      notifyListeners();
    }
  }

  /// Receive full tour
  Future<void> receiveFullTour(String relayId) async {
    _isReceivingTour = true;
    notifyListeners();
    try {
      await _repository.receiveFullTour(relayId);
      // Reload orders after receiving
      await loadIncomingOrders(relayId);
      await loadStockOrders(relayId);
    } catch (e) {
      rethrow;
    } finally {
      _isReceivingTour = false;
      notifyListeners();
    }
  }

  /// Deliver order to consumer
  Future<void> deliverOrder(String orderId, String relayId) async {
    try {
      await _repository.deliverOrder(orderId);
      // Reload stock orders after delivery
      await loadStockOrders(relayId);
    } catch (e) {
      rethrow;
    }
  }

  /// Get order by ID
  Future<Order> getOrderById(String orderId) async {
    return await _repository.fetchOrderById(orderId);
  }
}
