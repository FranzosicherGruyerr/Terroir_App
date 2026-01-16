import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/relay_provider.dart';
import '../../data/repositories/relay_repository.dart';
import 'qr_scanner_screen.dart';

class RelayDashboard extends StatefulWidget {
  const RelayDashboard({super.key});

  @override
  State<RelayDashboard> createState() => _RelayDashboardState();
}

class _RelayDashboardState extends State<RelayDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RelayRepository _repository = RelayRepository();
  late RelayProvider _relayProvider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _relayProvider = RelayProvider(_repository);
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final relayId = authProvider.currentUser!.id;

    await _relayProvider.loadIncomingOrders(relayId);
    await _relayProvider.loadStockOrders(relayId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _relayProvider,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestion Point Relais'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(
                icon: Icon(Icons.local_shipping),
                text: 'Arrivages',
              ),
              Tab(
                icon: Icon(Icons.people),
                text: 'Remise Client',
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildIncomingTab(),
            _buildStockTab(),
          ],
        ),
        floatingActionButton: _tabController.index == 1
            ? FloatingActionButton.extended(
                onPressed: () => _scanQRCode(context),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scanner QR'),
              )
            : null,
      ),
    );
  }

  Widget _buildIncomingTab() {
    return Consumer<RelayProvider>(
      builder: (context, relay, child) {
        if (relay.isLoadingIncoming) {
          return const Center(child: CircularProgressIndicator());
        }

        if (relay.incomingOrders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_shipping_outlined,
                    size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun arrivage en cours',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.orange.shade50,
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${relay.incomingOrders.length} colis en route',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: relay.incomingOrders.length,
                itemBuilder: (context, index) {
                  final order = relay.incomingOrders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.orange,
                        child: Icon(Icons.local_shipping, color: Colors.white),
                      ),
                      title: Text('Commande ${order.id.substring(0, 8)}...'),
                      subtitle: Text('${order.items.length} article(s)'),
                      trailing:
                          Text('${order.totalAmount.toStringAsFixed(2)} €'),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    relay.isReceivingTour ? null : () => _receiveTour(context),
                icon: relay.isReceivingTour
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle),
                label: const Text('Valider la réception de la tournée'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStockTab() {
    return Consumer<RelayProvider>(
      builder: (context, relay, child) {
        if (relay.isLoadingStock) {
          return const Center(child: CircularProgressIndicator());
        }

        if (relay.stockOrders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun colis en stock',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: relay.stockOrders.length,
          itemBuilder: (context, index) {
            final order = relay.stockOrders[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.inventory, color: Colors.white),
                ),
                title: Text('Commande ${order.id.substring(0, 8)}...'),
                subtitle: Text(
                    '${order.items.length} article(s) - ${order.totalAmount.toStringAsFixed(2)} €'),
                trailing: const Icon(Icons.qr_code),
                onTap: () => _showOrderDetails(context, order),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _receiveTour(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final relayId = authProvider.currentUser!.id;

    try {
      await _relayProvider.receiveFullTour(relayId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tournée reçue avec succès !')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  void _scanQRCode(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const QRScannerScreen(),
      ),
    );
  }

  void _showOrderDetails(BuildContext context, dynamic order) {
    // Show order details dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Commande ${order.id.substring(0, 8)}...'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Articles: ${order.items.length}'),
            Text('Total: ${order.totalAmount.toStringAsFixed(2)} €'),
            const SizedBox(height: 16),
            const Text('Articles:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ...order.items
                .map<Widget>((item) => Text(
                    '- ${item.productName} (${item.quantity} ${item.unit})'))
                .toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
