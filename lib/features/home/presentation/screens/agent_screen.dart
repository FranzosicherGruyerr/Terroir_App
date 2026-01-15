import 'package:flutter/material.dart';

class AgentScreen extends StatelessWidget {
  const AgentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Agents en Agence')),
      body: const Center(
        child: Text('Module Agents en Agence - À venir'),
      ),
    );
  }
}
