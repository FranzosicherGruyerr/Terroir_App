import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';

class RoleWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return Center(child: Text('Please log in'));
    }

    switch (user.role) {
      case 'consumer':
        return _buildConsumerInterface();
      case 'producer':
        return _buildProducerInterface();
      case 'delivery':
        return _buildDeliveryInterface();
      default:
        return Center(child: Text('Unknown role: ${user.role}'));
    }
  }

  Widget _buildConsumerInterface() {
    // Navigate to marketplace or embed
    return Center(child: Text('Consumer Dashboard - Marketplace'));
  }

  Widget _buildProducerInterface() {
    return Center(child: Text('Producer Dashboard - Stock Management'));
  }

  Widget _buildDeliveryInterface() {
    return Center(child: Text('Delivery Dashboard - Route Tracking'));
  }
}