import 'package:flutter/material.dart';

class RelayScreen extends StatelessWidget {
  const RelayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Relais de Distribution')),
      body: const Center(
        child: Text('Module Relais de Distribution - À venir'),
      ),
    );
  }
}
