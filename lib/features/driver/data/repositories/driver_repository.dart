import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../producer/data/models/product_model.dart';

class DriverRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch available pickups for driver (products that are available and not yet retrieved)
  Future<List<ProductModel>> fetchAvailablePickups() async {
    try {
      final response = await _supabase
          .from('products')
          .select('*, profiles(username)')
          .eq('is_available', true)
          .eq('is_retrieved', false);

      return response.map((json) => ProductModel.fromMap(json)).toList();
    } catch (e) {
      throw Exception(
          'Erreur lors du chargement des collectes disponibles: $e');
    }
  }

  /// Collect product by setting is_retrieved to true
  Future<void> collectProduct(String productId) async {
    try {
      await _supabase.from('products').update({
        'is_retrieved': true,
        'retrieved_at': DateTime.now().toIso8601String(),
      }).eq('id', productId);
    } catch (e) {
      throw Exception('Erreur lors de la collecte du produit: $e');
    }
  }
}
