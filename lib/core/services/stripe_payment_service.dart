import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// Service de paiement Stripe pour gérer les transactions
class StripePaymentService {
  static final StripePaymentService _instance =
      StripePaymentService._internal();
  factory StripePaymentService() => _instance;
  StripePaymentService._internal();

  /// Initialise Stripe avec la clé publique
  /// Cette méthode doit être appelée dans main() avant runApp()
  static void initialize(String publishableKey) {
    Stripe.publishableKey = publishableKey;
    Stripe.instance.applySettings();
  }

  /// Crée un PaymentIntent côté client (pour les tests)
  /// En production, cela devrait être fait côté serveur
  Future<String?> createPaymentIntent({
    required int amount, // Montant en centimes
    required String currency,
    required String customerEmail,
  }) async {
    try {
      // Note: En production, ceci devrait être fait côté serveur
      // Ici on simule la création d'un PaymentIntent
      final paymentIntent = await Stripe.instance.createPaymentMethod(
        params: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );

      return paymentIntent.id;
    } catch (e) {
      print('Erreur lors de la création du PaymentIntent: $e');
      return null;
    }
  }

  /// Initialise le PaymentSheet avec un client secret
  Future<void> initPaymentSheet(String clientSecret) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Terroir App',
          style: ThemeMode.system,
          allowsDelayedPaymentMethods: true,
        ),
      );
    } catch (e) {
      print('Erreur lors de l\'initialisation du PaymentSheet: $e');
      rethrow;
    }
  }

  /// Présente l'interface de paiement Stripe
  Future<bool> presentPaymentSheet() async {
    try {
      await Stripe.instance.presentPaymentSheet();
      return true;
    } catch (e) {
      print('Erreur lors de la présentation du PaymentSheet: $e');
      return false;
    }
  }

  /// Crée une méthode de paiement
  Future<PaymentMethod> createPaymentMethod() async {
    try {
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );
      return paymentMethod;
    } catch (e) {
      print('Erreur lors de la création de la méthode de paiement: $e');
      rethrow;
    }
  }
}
