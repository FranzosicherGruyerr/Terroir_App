import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final role = authProvider.currentUserRole;
        final username = authProvider.currentUsername;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Terroir Connect'),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: () async {
                  await authProvider.signOut();
                  Navigator.of(context).pushReplacementNamed('/login');
                },
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bienvenue, $username!',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Votre rôle: $role',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  _buildRoleDashboard(context, role),
                  const SizedBox(height: 40),
                  if (role == 'Producteur') _buildProducerAccessButton(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleDashboard(BuildContext context, String? role) {
    switch (role) {
      case 'Producteur':
        return Column(
          children: [
            const Text(
              'Dashboard Producteur',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to producer features
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonction Producteur à venir')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 60),
              ),
              child: const Text('Gérer mes produits'),
            ),
          ],
        );
      case 'Livreur':
        return Column(
          children: [
            const Text(
              'Dashboard Livreur',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to delivery features
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonction Livreur à venir')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 60),
              ),
              child: const Text('Voir les livraisons'),
            ),
          ],
        );
      case 'Consommateur':
        return Column(
          children: [
            const Text(
              'Dashboard Consommateur',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to consumer features
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Fonction Consommateur à venir')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 60),
              ),
              child: const Text('Parcourir les produits'),
            ),
          ],
        );
      default:
        return const Text('Rôle non reconnu');
    }
  }

  Widget _buildProducerAccessButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.of(context).pushNamed('/producer/stock');
      },
      icon: const Icon(Icons.inventory),
      label: const Text('Gérer mon stock'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(200, 60),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
    );
  }
}
