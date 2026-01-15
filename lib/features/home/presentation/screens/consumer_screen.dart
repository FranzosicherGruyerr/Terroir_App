import 'package:flutter/material.dart';

class ConsumerScreen extends StatelessWidget {
  const ConsumerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Consommateur')),
      body: const Center(
        child: Text('Module Consommateur - À venir'),
      ),
    );
  }
}
