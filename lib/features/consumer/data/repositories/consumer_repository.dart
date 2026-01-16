import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/order.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import '../models/profile_model.dart';
import '../../../producer/data/models/product_model.dart';

class ConsumerRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all available products (not retrieved)
  Future<List<ProductModel>> getAvailableProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select('*, profiles(username)')
          .eq('is_retrieved', false)
          .order('created_at', ascending: false);

      return response.map((json) => ProductModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des produits: $e');
    }
  }

  /// Create a new order
  Future<OrderModel> createOrder({
    required String consumerId,
    required List<OrderItem> items,
    required double totalAmount,
    String? deliveryAddress,
    String? relayId,
    String? notes,
  }) async {
    try {
      final orderData = {
        'consumer_id': consumerId,
        'total_amount': totalAmount,
        'status': 'pending',
        'delivery_address': deliveryAddress,
        'relay_id': relayId,
        'notes': notes,
      };

      final orderResponse =
          await _supabase.from('orders').insert(orderData).select().single();

      final order = OrderModel.fromMap(orderResponse);

      // Insert order items
      final orderItemsData =
          items.map((item) => OrderItemModel.fromEntity(item).toMap()).toList();
      await _supabase.from('order_items').insert(orderItemsData);

      return order;
    } catch (e) {
      throw Exception('Erreur lors de la création de la commande: $e');
    }
  }

  /// Get consumer's order history
  Future<List<OrderModel>> getConsumerOrders(String consumerId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select()
          .eq('consumer_id', consumerId)
          .order('created_at', ascending: false);

      return response.map((json) => OrderModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des commandes: $e');
    }
  }

  /// Get order items for a specific order
  Future<List<OrderItemModel>> getOrderItems(String orderId) async {
    try {
      final response =
          await _supabase.from('order_items').select().eq('order_id', orderId);

      return response.map((json) => OrderItemModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des articles: $e');
    }
  }

  /// Fetch products sorted by created_at
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select('*, profiles(username)')
          .eq('is_available', true)
          .eq('is_retrieved', false)
          .order('created_at', ascending: false);

      return response.map((json) => ProductModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des produits: $e');
    }
  }

  /// Fetch distribution relays
  Future<List<ProfileModel>> fetchRelays() async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('id, username, address')
          .eq('role', 'distribution_relay');

      return response.map((json) => ProfileModel.fromMap(json)).toList();
    } catch (e) {
      print('Erreur détaillée fetchRelays: $e');
      throw Exception('Erreur lors du chargement des points relais: $e');
    }
  }
}
