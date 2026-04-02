import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../config/theme.dart';
import '../../models/payment_model.dart';
import '../../repositories/payment_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';
import 'payment_screen.dart';

final _paymentDetailProvider = FutureProvider.family<PaymentModel?, String>((ref, id) async {
  return ref.read(paymentRepositoryProvider).getPaymentById(id);
});

class ReceiptScreen extends ConsumerWidget {
  final String paymentId;
  const ReceiptScreen({super.key, required this.paymentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentAsync = ref.watch(_paymentDetailProvider(paymentId));
    final pdfBytes = ref.watch(receiptPdfBytesProvider);
    final dateFormat = DateFormat('dd MMMM yyyy', 'fr');
    final timeFormat = DateFormat('HH:mm', 'fr');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reçu de paiement'),
        leading: IconButton(
          icon: const Icon(Icons.home_rounded),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          if (pdfBytes != null)
            IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: 'Partager le PDF',
              onPressed: () => _sharePdf(pdfBytes),
            ),
        ],
      ),
      body: paymentAsync.when(
        data: (payment) {
          if (payment == null) {
            return const Center(child: Text('Reçu introuvable'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Badge succès
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: AppGradients.headerGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Paiement confirmé !',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rs ${payment.montantTotal.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Détails du paiement
                _receiptCard(
                  title: 'Détails de la transaction',
                  icon: Icons.receipt_long_rounded,
                  children: [
                    _detailRow('Référence', payment.transactionRef ?? payment.id, bold: true),
                    _detailRow('Date', payment.paidAt != null ? dateFormat.format(payment.paidAt!) : 'N/A'),
                    _detailRow('Heure', payment.paidAt != null ? timeFormat.format(payment.paidAt!) : 'N/A'),
                    _detailRow('Mode de paiement', payment.modePaiement.label),
                    _detailRow('Statut', payment.statut.label, statusColor: AppColors.success),
                  ],
                ),
                const SizedBox(height: 12),

                // Montant
                _receiptCard(
                  title: 'Récapitulatif financier',
                  icon: Icons.payments_rounded,
                  children: [
                    _detailRow('Montant payé', 'Rs ${payment.montantTotal.toStringAsFixed(2)}', bold: true, large: true),
                  ],
                ),
                const SizedBox(height: 24),

                // Aperçu / Actions PDF
                if (pdfBytes != null) ...[
                  _pdfActionsCard(context, pdfBytes),
                  const SizedBox(height: 16),
                  // Aperçu PDF inline
                  Container(
                    height: 480,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: PdfPreview(
                        build: (_) async => pdfBytes,
                        allowPrinting: true,
                        allowSharing: true,
                        canChangeOrientation: false,
                        canChangePageFormat: false,
                        canDebug: false,
                        pdfFileName: 'recu_udm_${payment.id.substring(0, 8)}.pdf',
                        loadingWidget: const LoadingWidget(message: 'Chargement du PDF...'),
                        actions: const [],
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.info_outline, color: AppColors.info, size: 18),
                      SizedBox(width: 10),
                      Expanded(child: Text(
                        'Le PDF n\'est pas disponible dans cette session. Relancez le processus de paiement pour obtenir votre reçu.',
                        style: TextStyle(color: AppColors.info, fontSize: 13, height: 1.4),
                      )),
                    ]),
                  ),
                ],

                const SizedBox(height: 20),

                CustomButton(
                  text: 'Retour à l\'accueil',
                  onPressed: () => context.go('/home'),
                  outlined: true,
                  icon: Icons.home_rounded,
                ),
                const SizedBox(height: 16),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Conservez ce reçu comme preuve de paiement. Ce document fait office de confirmation officielle d\'inscription.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Chargement du reçu...'),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Future<void> _sharePdf(Uint8List bytes) async {
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'recu_udm_conference.pdf',
    );
  }

  Widget _pdfActionsCard(BuildContext context, Uint8List bytes) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.picture_as_pdf_rounded, size: 18, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Reçu PDF officiel', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
          ]),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          Row(children: [
            Expanded(
              child: _actionBtn(
                icon: Icons.print_rounded,
                label: 'Imprimer',
                color: AppColors.primary,
                onTap: () => Printing.layoutPdf(onLayout: (_) async => bytes),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionBtn(
                icon: Icons.share_rounded,
                label: 'Partager',
                color: AppColors.secondary,
                onTap: () => Printing.sharePdf(bytes: bytes, filename: 'recu_udm_conference.pdf'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionBtn(
                icon: Icons.download_rounded,
                label: 'Sauvegarder',
                color: AppColors.success,
                onTap: () => Printing.sharePdf(bytes: bytes, filename: 'recu_udm_conference.pdf'),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _actionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _receiptCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
          ]),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false, bool large = false, Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                fontSize: large ? 18 : 13,
                color: statusColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
