import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../../../core/services/stripe_payment_service.dart';

/// Widget de démonstration pour les paiements Stripe
class PaymentDemoScreen extends StatefulWidget {
  const PaymentDemoScreen({super.key});

  @override
  State<PaymentDemoScreen> createState() => _PaymentDemoScreenState();
}

class _PaymentDemoScreenState extends State<PaymentDemoScreen> {
  final StripePaymentService _paymentService = StripePaymentService();
  bool _isLoading = false;
  String _status = 'Prêt pour le paiement';

  /// Simule un paiement de test
  /// Note: En production, le client_secret devrait venir du serveur
  Future<void> _processPayment() async {
    setState(() {
      _isLoading = true;
      _status = 'Traitement en cours...';
    });

    try {
      // Simuler la création d'un PaymentIntent côté serveur
      // En production, appelez votre API backend ici
      const String testClientSecret =
          'pi_test_secret_...'; // Remplacer par un vrai secret

      // Initialiser le PaymentSheet
      await _paymentService.initPaymentSheet(testClientSecret);

      // Présenter l'interface de paiement
      final success = await _paymentService.presentPaymentSheet();

      if (success) {
        setState(() {
          _status = 'Paiement réussi !';
        });
      } else {
        setState(() {
          _status = 'Paiement annulé ou échoué';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Erreur: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement Stripe'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CardField(
              onCardChanged: (card) {
                // Gérer les changements de carte ici
                print('Carte changée: ${card?.brand}');
              },
            ),
            const SizedBox(height: 20),
            Text(
              _status,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _processPayment,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Payer 10.00€'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Note: Ceci est un exemple de démonstration.\n'
              'En production, utilisez un serveur backend pour créer les PaymentIntents.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
