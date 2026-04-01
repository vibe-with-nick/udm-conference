import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/payment_model.dart';
import '../../models/enums.dart';
import '../../repositories/registration_repository.dart';
import '../../repositories/payment_repository.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final String registrationId;
  const PaymentScreen({super.key, required this.registrationId});
  @override ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMode _paymentMode = PaymentMode.card;
  bool _isLoading = false;

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);
    try {
      final reg = await ref.read(registrationRepositoryProvider).getRegistration(widget.registrationId);
      final user = ref.read(authServiceProvider).currentUser!;

      final payment = PaymentModel(
        id: '', registrationId: reg.id, userId: user.uid,
        conferenceId: reg.conferenceId, montantTotal: reg.total,
        modePaiement: _paymentMode, statut: PaymentStatus.pending,
        createdAt: DateTime.now(),
      );

      final result = await ref.read(paymentRepositoryProvider).processPayment(payment);

      if (result.statut == PaymentStatus.completed) {
        // Generate receipt
        final userModel = await ref.read(currentUserProvider.future);
        await ref.read(paymentRepositoryProvider).generateReceipt(
          payment: result, participantName: userModel?.fullName ?? 'N/A',
          participantEmail: userModel?.email ?? '', conferenceTitre: 'Conference',
          typeParticipation: reg.typeParticipation.label,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Paiement effectue avec succes !'), backgroundColor: AppColors.success),
          );
          context.go('/home');
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mode de paiement', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...PaymentMode.values.map((mode) => RadioListTile<PaymentMode>(
              title: Text(mode.label),
              value: mode, groupValue: _paymentMode,
              onChanged: (v) => setState(() => _paymentMode = v!),
            )),
            const SizedBox(height: 32),
            CustomButton(text: 'Confirmer le paiement', onPressed: _processPayment, isLoading: _isLoading, icon: Icons.payment),
          ],
        ),
      ),
    );
  }
}
