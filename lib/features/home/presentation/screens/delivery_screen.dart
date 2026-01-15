import 'package:flutter/material.dart';

class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Livreurs')),
      body: const Center(
        child: Text('Module Livreurs - À venir'),
      ),
    );
  }
}
