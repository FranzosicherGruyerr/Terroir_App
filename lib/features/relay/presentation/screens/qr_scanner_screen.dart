import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/relay_provider.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner QR Code'),
        actions: [
          IconButton(
            color: Colors.white,
            icon: ValueListenableBuilder(
              valueListenable: cameraController.torchState,
              builder: (context, state, child) {
                switch (state) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off, color: Colors.grey);
                  case TorchState.on:
                    return const Icon(Icons.flash_on, color: Colors.yellow);
                }
              },
            ),
            iconSize: 32.0,
            onPressed: () => cameraController.toggleTorch(),
          ),
          IconButton(
            color: Colors.white,
            icon: ValueListenableBuilder(
              valueListenable: cameraController.cameraFacingState,
              builder: (context, state, child) {
                switch (state) {
                  case CameraFacing.front:
                    return const Icon(Icons.camera_front);
                  case CameraFacing.back:
                    return const Icon(Icons.camera_rear);
                }
              },
            ),
            iconSize: 32.0,
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _onQRCodeDetected(barcode.rawValue!);
              break;
            }
          }
        },
      ),
    );
  }

  Future<void> _onQRCodeDetected(String qrCode) async {
    // Assume QR code contains order ID
    final orderId = qrCode.trim();

    try {
      final relayProvider = Provider.of<RelayProvider>(context, listen: false);
      final order = await relayProvider.getOrderById(orderId);

      if (context.mounted) {
        _showOrderConfirmationDialog(context, order);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur lors du chargement de la commande: $e')),
        );
        Navigator.of(context).pop();
      }
    }
  }

  void _showOrderConfirmationDialog(BuildContext context, dynamic order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la remise'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Commande: ${order.id.substring(0, 8)}...'),
            const SizedBox(height: 8),
            Text('Client: ${order.consumerId}'), // TODO: Get consumer name
            const SizedBox(height: 8),
            Text('Articles: ${order.items.length}'),
            Text('Total: ${order.totalAmount.toStringAsFixed(2)} €'),
            const SizedBox(height: 16),
            const Text('Détails des articles:',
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
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => _confirmDelivery(context, order.id),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirmer la remise'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelivery(BuildContext context, String orderId) async {
    Navigator.of(context).pop(); // Close dialog
    Navigator.of(context).pop(); // Close scanner

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final relayId = authProvider.currentUser!.id;

    try {
      final relayProvider = Provider.of<RelayProvider>(context, listen: false);
      await relayProvider.deliverOrder(orderId, relayId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Colis remis avec succès !')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la remise: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
