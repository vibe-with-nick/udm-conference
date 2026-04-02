import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/payment_model.dart';
import '../../models/enums.dart';
import '../../repositories/registration_repository.dart';
import '../../repositories/payment_repository.dart';
import '../../repositories/conference_repository.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/email_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

// Provider global pour passer les bytes PDF à l'écran du reçu
final receiptPdfBytesProvider = StateProvider<Uint8List?>((ref) => null);
final receiptPaymentIdProvider = StateProvider<String?>((ref) => null);

class PaymentScreen extends ConsumerStatefulWidget {
  final String registrationId;
  const PaymentScreen({super.key, required this.registrationId});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMode _paymentMode = PaymentMode.card;
  bool _isLoading = false;

  final _cardNumberCtrl = TextEditingController();
  final _cardNameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _refVirementCtrl = TextEditingController();

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _cardNameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _refVirementCtrl.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);
    try {
      final reg = await ref.read(registrationRepositoryProvider).getRegistration(widget.registrationId);
      final user = ref.read(authServiceProvider).currentUser!;

      // Récupérer les infos complètes de la conférence
      String conferenceTitre = 'Conférence UDM';
      DateTime? dateDebut;
      DateTime? dateFin;
      String? lieu;

      try {
        final conf = await ref.read(conferenceRepositoryProvider).getConference(reg.conferenceId);
        conferenceTitre = conf.titre;
        dateDebut = conf.dateDebut;
        dateFin = conf.dateFin;
        lieu = conf.lieu;
      } catch (_) {}

      final payment = PaymentModel(
        id: '',
        registrationId: reg.id,
        userId: user.uid,
        conferenceId: reg.conferenceId,
        montantTotal: reg.total,
        modePaiement: _paymentMode,
        statut: PaymentStatus.pending,
        createdAt: DateTime.now(),
      );

      // Traiter le paiement (simulation)
      final result = await ref.read(paymentRepositoryProvider).processPayment(payment);

      if (result.statut == PaymentStatus.completed) {
        // Récupérer le nom du participant
        final userModel = await ref.read(currentUserProvider.future);
        final participantName = userModel?.fullName ?? user.displayName ?? 'N/A';
        final participantEmail = userModel?.email ?? user.email ?? '';

        // Générer le reçu PDF (avec date, lieu, conférence)
        final receiptResult = await ref.read(paymentRepositoryProvider).generateReceipt(
          payment: result,
          participantName: participantName,
          participantEmail: participantEmail,
          conferenceTitre: conferenceTitre,
          typeParticipation: reg.typeParticipation.label,
          conferenceDateDebut: dateDebut,
          conferenceDateFin: dateFin,
          conferenceLieu: lieu,
          optionHotel: reg.optionHotel,
          optionTransport: reg.optionTransport,
          hotelChoisi: reg.hotelChoisi,
        );

        // Stocker les bytes PDF et l'ID du paiement pour l'écran du reçu
        ref.read(receiptPdfBytesProvider.notifier).state = receiptResult.bytes;
        ref.read(receiptPaymentIdProvider.notifier).state = result.id;

        // Naviguer vers le reçu immédiatement — l'email part en arrière-plan
        if (mounted) {
          context.go('/receipt/${result.id}');
        }

        // Envoyer l'email en arrière-plan sans bloquer la navigation
        if (participantEmail.isNotEmpty) {
          ref.read(emailServiceProvider).sendReceiptEmail(
            email: participantEmail,
            participantName: participantName,
            pdfBytes: receiptResult.bytes,
            payment: result,
            conferenceTitre: conferenceTitre,
            conferenceLieu: lieu,
            conferenceDateDebut: dateDebut,
            conferenceDateFin: dateFin,
          ).then((sent) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    sent
                        ? 'Reçu envoyé à $participantEmail'
                        : 'Email non envoyé — votre reçu PDF est disponible dans l\'app',
                  ),
                  backgroundColor: sent ? AppColors.success : AppColors.warning,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 5),
                ),
              );
            }
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Échec du paiement. Veuillez réessayer.'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final regAsync = ref.watch(_registrationDetailProvider(widget.registrationId));

    return Scaffold(
      appBar: AppBar(title: const Text('Paiement sécurisé')),
      body: regAsync.when(
        data: (reg) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Résumé du montant
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppGradients.headerGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(children: [
                  const Icon(Icons.payment_rounded, color: Colors.white70, size: 36),
                  const SizedBox(height: 8),
                  const Text('Montant total à payer', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    'Rs ${reg.total.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      reg.typeParticipation.label,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 28),

              const Text('Mode de paiement', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 12),

              ...PaymentMode.values.map((mode) => _paymentModeCard(mode)),
              const SizedBox(height: 20),

              if (_paymentMode == PaymentMode.card) _buildCardForm(),
              if (_paymentMode == PaymentMode.bankTransfer) _buildBankTransferInfo(),
              if (_paymentMode == PaymentMode.university) _buildUniversityInfo(),

              const SizedBox(height: 24),

              // Info simulation
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                ),
                child: const Row(children: [
                  Icon(Icons.info_outline, color: AppColors.info, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Simulation — Aucun vrai paiement n\'est effectué. Un reçu PDF sera généré automatiquement.',
                      style: TextStyle(color: AppColors.info, fontSize: 12, height: 1.4),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: const Row(children: [
                  Icon(Icons.security, color: AppColors.success, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Paiement sécurisé — vos données sont protégées',
                      style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Confirmer et payer Rs ${reg.total.toStringAsFixed(0)}',
                onPressed: _processPayment,
                isLoading: _isLoading,
                icon: Icons.lock_rounded,
              ),
            ],
          ),
        ),
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _paymentModeCard(PaymentMode mode) {
    final isSelected = _paymentMode == mode;
    final icons = {
      PaymentMode.card: Icons.credit_card_rounded,
      PaymentMode.university: Icons.account_balance_rounded,
      PaymentMode.bankTransfer: Icons.swap_horiz_rounded,
    };
    final subtitles = {
      PaymentMode.card: 'Visa, Mastercard',
      PaymentMode.university: 'Compte étudiant UDM',
      PaymentMode.bankTransfer: 'Virement bancaire',
    };

    return GestureDetector(
      onTap: () => setState(() => _paymentMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFDDE3EE),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icons[mode], color: isSelected ? Colors.white : AppColors.textSecondary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(mode.label, style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? AppColors.primary : AppColors.textPrimary)),
            Text(subtitles[mode]!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ])),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        ]),
      ),
    );
  }

  Widget _buildCardForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Informations de carte', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
      const SizedBox(height: 12),
      TextField(
        controller: _cardNameCtrl,
        decoration: const InputDecoration(labelText: 'Nom sur la carte', prefixIcon: Icon(Icons.person_outline)),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _cardNumberCtrl,
        decoration: const InputDecoration(labelText: 'Numéro de carte', prefixIcon: Icon(Icons.credit_card), hintText: '4242 4242 4242 4242'),
        keyboardType: TextInputType.number,
        maxLength: 19,
      ),
      Row(children: [
        Expanded(child: TextField(
          controller: _expiryCtrl,
          decoration: const InputDecoration(labelText: 'MM/AA', prefixIcon: Icon(Icons.date_range_outlined)),
          maxLength: 5,
        )),
        const SizedBox(width: 12),
        Expanded(child: TextField(
          controller: _cvvCtrl,
          decoration: const InputDecoration(labelText: 'CVV', prefixIcon: Icon(Icons.lock_outline)),
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
        )),
      ]),
    ]);
  }

  Widget _buildBankTransferInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.info_outline, color: AppColors.info, size: 18),
          SizedBox(width: 8),
          Text('Coordonnées bancaires', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.info)),
        ]),
        const SizedBox(height: 12),
        _bankRow('Banque:', 'Mauritius Commercial Bank'),
        _bankRow('IBAN:', 'MU17 BOMM 0101 1010 3030 0200 000M'),
        _bankRow('BIC/SWIFT:', 'MCBLMUMU'),
        _bankRow('Bénéficiaire:', 'Université des Mascareignes'),
        const SizedBox(height: 8),
        const Text('Référence obligatoire à indiquer:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _refVirementCtrl,
          decoration: const InputDecoration(
            labelText: 'Votre référence de virement',
            prefixIcon: Icon(Icons.receipt_outlined),
            hintText: 'Ex: CONF-2025-VOTRENOM',
          ),
        ),
      ]),
    );
  }

  Widget _bankRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
      ]),
    );
  }

  Widget _buildUniversityInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.account_balance_rounded, color: AppColors.warning, size: 18),
          SizedBox(width: 8),
          Text('Paiement via compte universitaire', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.warning)),
        ]),
        SizedBox(height: 10),
        Text(
          'Le montant sera débité de votre compte universitaire UDM. Assurez-vous d\'avoir un solde suffisant. La confirmation sera envoyée par email.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
        ),
      ]),
    );
  }
}

final _registrationDetailProvider = FutureProvider.family((ref, String id) async {
  return ref.read(registrationRepositoryProvider).getRegistration(id);
});
