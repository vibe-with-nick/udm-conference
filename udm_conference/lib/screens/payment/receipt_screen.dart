import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/custom_button.dart';

class ReceiptScreen extends StatelessWidget {
  final String paymentId;
  const ReceiptScreen({super.key, required this.paymentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recu de paiement')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 16),
            const Text('Paiement confirme !', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            CustomButton(text: 'Telecharger le recu PDF', icon: Icons.download, onPressed: () {}),
          ],
        ),
      ),
    );
  }
}
