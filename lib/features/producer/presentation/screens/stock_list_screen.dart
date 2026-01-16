import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/producer_provider.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  Map<String, dynamic>? _statistics;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final producerProvider =
        Provider.of<ProducerProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      try {
        final stats = await producerProvider
            .getProducerStatistics(authProvider.currentUser!.id);
        if (mounted) {
          setState(() {
            _statistics = stats;
          });
        }
      } catch (e) {
        // Silently fail for now
      }
    }
  }

  Future<void> _loadProducts() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final producerProvider =
        Provider.of<ProducerProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      await producerProvider.loadProducts(authProvider.currentUser!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Stock'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/producer/orders');
            },
            icon: const Icon(Icons.list_alt),
            tooltip: 'Gérer les commandes',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/producer/add-product');
            },
            icon: const Icon(Icons.add),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/producer/qr-scanner');
            },
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: Consumer<ProducerProvider>(
        builder: (context, producerProvider, child) {
          if (producerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              if (_statistics != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    '📊 ${_statistics!['totalProducts']} produits | ${_statistics!['soldProducts']} vendus | ${_statistics!['pendingOrders']} commandes',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              Expanded(
                child: producerProvider.products.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucun produit en stock',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Ajoutez votre premier produit',
                              style: TextStyle(color: Colors.grey),
          return Column(
            children: [
              if (_statistics != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    '📊 ${_statistics!['totalProducts']} produits | ${_statistics!['soldProducts']} vendus | ${_statistics!['pendingOrders']} commandes',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              Expanded(
                child: producerProvider.products.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucun produit en stock',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Ajoutez votre premier produit',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProducts,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: producerProvider.products.length,
                          itemBuilder: (context, index) {
                            final product = producerProvider.products[index];

          return Column(
            children: [
              if (_statistics != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    '📊 ${_statistics!['totalProducts']} produits | ${_statistics!['soldProducts']} vendus | ${_statistics!['pendingOrders']} commandes',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: producerProvider.products.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Aucun produit en stock',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Ajoutez votre premier produit',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: producerProvider.products.length,
                          itemBuilder: (context, index) {
                            final product = producerProvider.products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quantité: ${product.quantity} ${product.unit}'),
                        Text(
                          'Position: ${product.latitude.toStringAsFixed(4)}, ${product.longitude.toStringAsFixed(4)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Créé le: ${product.createdAt.day}/${product.createdAt.month}/${product.createdAt.year}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: product.isRetrieved
                                ? Colors.green
                                : Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            product.isRetrieved ? 'Récupéré' : 'Disponible',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              '/producer/edit-product',
                              arguments: product,
                            );
                          },
                        ),
                        IconButton(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Archiver le produit'),
                                content: Text(
                                    'Voulez-vous archiver "${product.name}" ? Il ne sera plus visible dans le catalogue.'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Archiver'),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed == true) {
                              try {
                                await producerProvider
                                    .archiveProduct(product.id);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Produit archivé')),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Erreur: $e')),
                                  );
                                }
                              }
                            }
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
           );
         },
       ),
     );
   }
 }
}
