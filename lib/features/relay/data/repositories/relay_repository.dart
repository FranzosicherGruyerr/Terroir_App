import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../consumer/data/models/order_model.dart';
import '../../../consumer/data/models/order_item_model.dart';

class RelayRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get incoming orders for the current relay (status: 'assigned' or 'picked_up')
  Future<List<OrderModel>> getIncomingOrders(String relayId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('*, order_items(*)')
          .eq('relay_id', relayId)
          .or('status.eq.assigned,status.eq.picked_up');

      final orders = response.map((json) => OrderModel.fromMap(json)).toList();

      // Populate items for each order
      for (var order in orders) {
        final itemsResponse = await _supabase
            .from('order_items')
            .select()
            .eq('order_id', order.id);
        order.items.addAll(
            itemsResponse.map((json) => OrderItemModel.fromMap(json)).toList());
      }

      return orders;
    } catch (e) {
      print('Erreur détaillée getIncomingOrders: $e');
      throw Exception('Erreur lors du chargement des arrivages: $e');
    }
  }

  /// Get in stock orders for the current relay (status: 'in_relay')
  Future<List<OrderModel>> getInStockOrders(String relayId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('*, order_items(*), profiles!consumer_id(username)')
          .eq('relay_id', relayId)
          .eq('status', 'in_relay');

      final orders = response.map((json) => OrderModel.fromMap(json)).toList();

      // Populate items for each order
      for (var order in orders) {
        final itemsResponse = await _supabase
            .from('order_items')
            .select()
            .eq('order_id', order.id);
        order.items.addAll(
            itemsResponse.map((json) => OrderItemModel.fromMap(json)).toList());
      }

      return orders;
    } catch (e) {
      print('Erreur détaillée getInStockOrders: $e');
      throw Exception('Erreur lors du chargement du stock: $e');
    }
  }

  /// Receive tournee - update all incoming orders to 'in_relay' status and set received_at_relay_at
  Future<void> receiveTournee(String relayId) async {
    try {
      await _supabase.rpc('receive_all_orders_at_relay', params: {
        'relay_id_param': relayId,
      });
    } catch (e) {
      print('Erreur détaillée receiveTournee: $e');
      throw Exception('Erreur lors de la réception de la tournée: $e');
    }
  }

  /// Deliver order to consumer
  Future<void> deliverOrder(String orderId) async {
    try {
      await _supabase.from('orders').update({
        'status': 'completed',
        'delivered_to_consumer_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);
    } catch (e) {
      throw Exception('Erreur lors de la remise du colis: $e');
    }
  }

  /// Fetch order details by ID
  Future<OrderModel> fetchOrderById(String orderId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('*, order_items(*), profiles!consumer_id(username)')
          .eq('id', orderId)
          .single();

      final order = OrderModel.fromMap(response);

      final itemsResponse =
          await _supabase.from('order_items').select().eq('order_id', orderId);
      order.items.addAll(
          itemsResponse.map((json) => OrderItemModel.fromMap(json)).toList());

      return order;
    } catch (e) {
      throw Exception('Erreur lors du chargement de la commande: $e');
    }
  }
}
